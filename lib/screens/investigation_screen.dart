import 'package:flutter/material.dart';

import '../audio/sound.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/investigation.dart';
import '../logic/progression.dart';
import '../logic/scoring.dart';
import '../mascot/mascot_controller.dart';
import '../mascot/mascot_reactions.dart';
import '../mascot/tilik_companion.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/motion.dart';
import '../ui/tokens.dart';
import '../widgets/evidence.dart';
import 'result_screen.dart';

class InvestigationScreen extends StatefulWidget {
  const InvestigationScreen({super.key, required this.scamCase});

  final ScamCase scamCase;

  @override
  State<InvestigationScreen> createState() => _InvestigationScreenState();
}

class _InvestigationScreenState extends State<InvestigationScreen> {
  late final InvestigationController _ctrl = InvestigationController(widget.scamCase);
  bool _deciding = false;
  int _artifactIndex = 0;

  /// Evidence tabs already shown once; their arrival animation doesn't replay.
  final Set<int> _seenArtifacts = {};
  bool? _verdictScam;
  int? _actionIndex;

  /// TILIK's reactions are driven by what the player does, and nothing else.
  /// The first piece of evidence is open from the start, so that is what he looks at.
  late final MascotController _mascot = MascotController()..onEvidence(_case.artifacts.first.kind);

  /// Whether TILIK has asked the player to start tapping.
  bool _invited = false;

  /// The player's own choice; null = decided by [_collapsed].
  bool? _companionCollapsed;

  ScamCase get _case => widget.scamCase;

  @override
  void initState() {
    super.initState();
    Sound.instance.enterScene(this, MusicScene.investigation);
    // The first piece of evidence arrives as the case opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Fx.message(context);
    });
  }

  @override
  void dispose() {
    Sound.instance.leaveScene(this);
    _ctrl.dispose();
    _mascot.dispose();
    super.dispose();
  }

  /// On short phones TILIK makes room once there is an explanation to read.
  bool get _collapsed => _companionCollapsed ?? (_ctrl.event != null && MediaQuery.sizeOf(context).height < 700);

  void _react(GameEvent e) {
    final reaction = _mascot.onEvent(e);
    final voice = reaction.voice;
    if (voice != null) Fx.voice(context, voice);
  }

  /// Once TILIK has looked at the evidence he asks the player to start, unless
  /// they already have. His whistle only plays when the line can be read.
  void _invite() {
    if (_invited || _ctrl.event != null) return;
    _invited = true;
    if (_collapsed || !context.appRead.companion) {
      _mascot.onEvent(GameEvent.caseStarted);
    } else {
      _react(GameEvent.caseStarted);
    }
  }

  // ---- Examine -------------------------------------------------------------

  void _onSegTap(Seg seg) {
    switch (_ctrl.tap(seg)) {
      case TapOutcome.foundClue:
        final clue = (_ctrl.event as FoundEvent).clue;
        clue.kind == ClueKind.goodSign ? Fx.goodSign(context) : Fx.found(context);
        if (_ctrl.allFound) {
          _react(GameEvent.allEvidenceFound);
        } else if (clue.kind == ClueKind.goodSign) {
          _react(GameEvent.goodSignFound);
        } else {
          _react(_ctrl.foundCount == 1 ? GameEvent.firstClueFound : GameEvent.clueFound);
        }
      case TapOutcome.miss:
        Fx.miss(context);
        _react(GameEvent.decoySelected);
      case TapOutcome.alreadyFound:
      case TapOutcome.alreadyChecked:
        Fx.tap(context);
    }
  }

  Future<void> _onHint() async {
    final s = context.s;
    final app = context.appRead;
    final clue = _ctrl.nextHintClue;
    if (clue == null) {
      _snack(s.noMoreHints);
      return;
    }
    final free = _ctrl.hintsUsed == 0;
    final ok = await showAppDialog<bool>(
      context: context,
      title: s.hint,
      body: '${free ? s.hintFree : s.hintCost(Rewards.hintCost, app.coins)} ${s.hintPenalty}',
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(s.useHint)),
      ],
    );
    if (ok != true || !mounted) return;
    if (!app.payForHint(hintsUsedSoFar: _ctrl.hintsUsed)) {
      _snack(s.notEnoughCoins);
      return;
    }
    setState(() => _artifactIndex = _case.artifactIndexFor(clue.id));
    Fx.hint(context);
    _ctrl.useHint(clue);
    _react(GameEvent.hintUsed);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _showEvidenceList() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder:
          (ctx) => InvestigationScope(
            controller: _ctrl,
            lang: context.appRead.lang,
            onSegTap: (_) {},
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.6,
              maxChildSize: 0.92,
              builder:
                  (ctx, scroll) => ListView(
                    controller: scroll,
                    padding: const EdgeInsets.only(bottom: Sp.xxl),
                    children: [
                      SectionHeading(
                        context.s.yourEvidence,
                        padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.m),
                      ),
                      _EvidenceList(controller: _ctrl, detailed: true),
                    ],
                  ),
            ),
          ),
    );
  }

  // ---- Decide --------------------------------------------------------------

  void _setDeciding(bool v) {
    Fx.tap(context);
    setState(() => _deciding = v);
    if (!v) _invite();
  }

  void _submit() {
    final app = context.appRead;
    final action = _case.actions[_actionIndex!];
    final verdictCorrect = _verdictScam == _case.isScam;
    final breakdown = scoreAttempt(
      scamCase: _case,
      foundCount: _ctrl.foundCount,
      falseFlags: _ctrl.falseFlags,
      hintsUsed: _ctrl.hintsUsed,
      verdictCorrect: verdictCorrect,
      actionQuality: action.quality,
    );
    final result = CaseResult(
      caseId: _case.id,
      foundClueIds: _ctrl.found,
      falseFlags: _ctrl.falseFlags,
      hintsUsed: _ctrl.hintsUsed,
      verdictCorrect: verdictCorrect,
      actionIndex: _actionIndex!,
      breakdown: breakdown,
    );
    final reward = app.submitResult(_case, result);
    verdictCorrect ? Fx.celebrate(context) : Fx.gentle(context);
    Navigator.of(context).pushReplacement(
      appRoute(context, ResultScreen(scamCase: _case, result: result, reward: reward, foundOrder: _ctrl.foundOrder)),
    );
  }

  Future<void> _confirmLeave() async {
    final s = context.s;
    final nav = Navigator.of(context);
    final leave = await showAppDialog<bool>(
      context: context,
      title: s.leaveTitle,
      body: s.leaveBody,
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(s.leave)),
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.stay)),
      ],
    );
    if (leave == true) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final reduce = MediaQuery.of(context).disableAnimations;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _deciding ? _setDeciding(false) : _confirmLeave();
      },
      child: InvestigationScope(
        controller: _ctrl,
        lang: app.lang,
        onSegTap: _onSegTap,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: _deciding ? MaterialLocalizations.of(context).backButtonTooltip : s.leave,
              icon: Icon(_deciding ? Icons.arrow_back_rounded : Icons.close_rounded),
              onPressed: () => _deciding ? _setDeciding(false) : _confirmLeave(),
            ),
            title: Text(_case.title.of(app.lang), overflow: TextOverflow.ellipsis),
            actions: [
              if (!_deciding)
                IconButton(tooltip: s.hint, icon: const Icon(Icons.lightbulb_outline_rounded), onPressed: _onHint),
              const SizedBox(width: Sp.xs),
            ],
          ),
          body: AnimatedSwitcher(
            duration: reduce ? Duration.zero : Motion.medium,
            switchInCurve: Motion.decelerate,
            switchOutCurve: Curves.easeIn,
            transitionBuilder:
                (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
            child:
                _deciding
                    ? KeyedSubtree(key: const ValueKey('decide'), child: _buildDecide(s))
                    : KeyedSubtree(key: const ValueKey('examine'), child: _buildExamine(s)),
          ),
        ),
      ),
    );
  }

  Widget _buildExamine(AppLocalizations s) {
    final lang = context.app.lang;
    final artifacts = _case.artifacts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _ctrl,
          builder:
              (context, _) => Padding(
                padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CountUp(
                      value: _ctrl.foundCount,
                      style: T.footnote,
                      duration: Motion.medium,
                      format: (v) => s.evidenceProgress(v, _ctrl.totalClues),
                    ),
                    const SizedBox(height: Sp.s),
                    SegmentedProgress(total: _ctrl.totalClues, filled: _ctrl.foundCount),
                  ],
                ),
              ),
        ),
        if (artifacts.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.m),
            child: SegmentedControl<int>(
              options: [for (final (i, a) in artifacts.indexed) (i, a.tabLabel.of(lang))],
              value: _artifactIndex,
              onChanged: (i) {
                Fx.tap(context);
                if (!_seenArtifacts.contains(i)) {
                  Fx.message(context);
                  _mascot.onEvidence(artifacts[i].kind);
                }
                setState(() => _artifactIndex = i);
              },
            ),
          ),
        const Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
        Expanded(
          child: LayoutBuilder(
            builder:
                (context, space) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView(
                        key: PageStorageKey('artifact-$_artifactIndex'),
                        padding: EdgeInsets.zero,
                        children: [
                          ArtifactView(artifacts[_artifactIndex], animateIn: _seenArtifacts.add(_artifactIndex)),
                        ],
                      ),
                    ),
                    ConstrainedBox(
                      // However much TILIK and the explanation have to say, the evidence keeps its share.
                      constraints: BoxConstraints(maxHeight: space.maxHeight * 0.6),
                      child: _FindingPanel(
                        controller: _ctrl,
                        onShowEvidence: _showEvidenceList,
                        onDecide: () => _setDeciding(true),
                        // TILIK says the same thing himself (see [_invite]), so the hint is not repeated.
                        showIdleHint: !(context.app.companion && !_collapsed),
                        companion: ListenableBuilder(
                          listenable: _ctrl,
                          builder:
                              (context, _) => TilikCompanion(
                                controller: _mascot,
                                collapsed: _collapsed,
                                onToggle: () {
                                  Fx.tap(context);
                                  setState(() => _companionCollapsed = !_collapsed);
                                },
                                onSettled: _invite,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecide(AppLocalizations s) {
    final lang = context.app.lang;
    final ready = _verdictScam != null && _actionIndex != null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: Sp.xl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, 0),
                child: Semantics(header: true, child: Text(s.decisionTitle, style: T.title1)),
              ),
              SectionHeading(s.yourEvidence, padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, Sp.s)),
              if (_ctrl.foundCount == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
                  child: Text(s.noEvidenceYet, style: T.callout),
                )
              else
                _EvidenceList(controller: _ctrl, detailed: false),
              SectionHeading(s.verdictQuestion),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _VerdictTile(
                        title: s.verdictScam,
                        subtitle: s.verdictScamSub,
                        icon: Icons.gpp_bad_outlined,
                        iconColor: C.danger,
                        selectedFill: C.dangerMark,
                        selected: _verdictScam == true,
                        onTap: () {
                          Fx.tap(context);
                          setState(() => _verdictScam = true);
                        },
                      ),
                    ),
                    const SizedBox(width: Sp.m),
                    Expanded(
                      child: _VerdictTile(
                        title: s.verdictLegit,
                        subtitle: s.verdictLegitSub,
                        icon: Icons.verified_user_outlined,
                        iconColor: C.success,
                        selectedFill: C.successMark,
                        selected: _verdictScam == false,
                        onTap: () {
                          Fx.tap(context);
                          setState(() => _verdictScam = false);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SectionHeading(s.actionQuestion),
              GroupedSection(
                dividerIndent: Sp.l + 28 + Sp.m,
                children: [
                  for (final (i, a) in _case.actions.indexed)
                    Semantics(
                      selected: _actionIndex == i,
                      inMutuallyExclusiveGroup: true,
                      child: GroupedRow(
                        title: a.text.of(lang),
                        leading: _RadioMark(selected: _actionIndex == i),
                        showChevron: false,
                        onTap: () {
                          Fx.tap(context);
                          setState(() => _actionIndex = i);
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        BottomActions(
          showDivider: true,
          children: [PrimaryButton(label: s.checkAnswer, onPressed: ready ? _submit : null)],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

/// Bottom of the examine phase: the latest finding, then the actions.
class _FindingPanel extends StatelessWidget {
  const _FindingPanel({
    required this.controller,
    required this.onShowEvidence,
    required this.onDecide,
    required this.companion,
    required this.showIdleHint,
  });

  final InvestigationController controller;
  final VoidCallback onShowEvidence;
  final VoidCallback onDecide;

  /// TILIK's "says" row; sits above the finding so it never covers evidence.
  final Widget companion;

  /// Whether the "tap anything suspicious" hint shows before the first tap.
  final bool showIdleHint;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final reduce = MediaQuery.of(context).disableAnimations;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final e = controller.event;
        return DecoratedBox(
          decoration: const BoxDecoration(color: C.surface, border: Border(top: Stroke.border)),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: Sp.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedSize(
                  duration: reduce ? Duration.zero : Motion.medium,
                  curve: Motion.decelerate,
                  alignment: Alignment.topCenter,
                  child: companion,
                ),
                Flexible(
                  child: AnimatedSize(
                    duration: reduce ? Duration.zero : Motion.medium,
                    curve: Motion.decelerate,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: reduce ? Duration.zero : Motion.medium,
                      switchInCurve: Motion.decelerate,
                      transitionBuilder:
                          (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(anim),
                              child: child,
                            ),
                          ),
                      child: KeyedSubtree(
                        key: ValueKey(e?.stamp ?? -1),
                        child: _ScrollIfTall(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, Sp.m),
                            child: _FindingContent(event: e, controller: controller, showIdleHint: showIdleHint),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
                  child: Row(
                    children: [
                      Tooltip(
                        message: s.yourEvidence,
                        child: SecondaryButton(
                          expand: false,
                          icon: Icons.format_list_numbered_rounded,
                          label: '${controller.foundCount}',
                          onPressed: controller.foundCount == 0 ? null : onShowEvidence,
                        ),
                      ),
                      const SizedBox(width: Sp.m),
                      Expanded(child: PrimaryButton(label: s.makeDecision, onPressed: onDecide)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// As tall as its child while there is room; beyond that it scrolls, and shows
/// a scrollbar so the player can tell there is more.
class _ScrollIfTall extends StatefulWidget {
  const _ScrollIfTall({required this.child});
  final Widget child;

  @override
  State<_ScrollIfTall> createState() => _ScrollIfTallState();
}

class _ScrollIfTallState extends State<_ScrollIfTall> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawScrollbar(
      controller: _scroll,
      thumbVisibility: true,
      thumbColor: C.inkSecondary,
      thickness: 4,
      radius: const Radius.circular(2),
      child: SingleChildScrollView(controller: _scroll, child: widget.child),
    );
  }
}

class _FindingContent extends StatelessWidget {
  const _FindingContent({required this.event, required this.controller, required this.showIdleHint});
  final TrayEvent? event;
  final InvestigationController controller;
  final bool showIdleHint;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final e = event;
    switch (e) {
      case FoundEvent(:final clue, :final seg):
        // The pin's colour says red flag or trust sign; screen readers get it in words.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: clue.kind == ClueKind.redFlag ? s.redFlag : s.trustSign,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: EvidencePin(number: controller.numberOf(clue.id), kind: clue.kind, size: 24, animate: true),
              ),
            ),
            const SizedBox(width: Sp.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(clue.label.of(lang), style: T.headline),
                  const SizedBox(height: Sp.xs),
                  Text(clue.explanation.of(lang), style: T.callout.copyWith(fontSize: 15)),
                  if (seg.isLink) ...[
                    const SizedBox(height: Sp.m),
                    _LinkAnatomy(url: seg.linkAddress(lang), domain: seg.linkDomain!),
                  ],
                ],
              ),
            ),
          ],
        );
      case MissEvent(:final seg, :final stamp):
        // A gentle sideways shake says "not this one"; the note explains why.
        return Shake(
          trigger: stamp,
          distance: 5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: C.sunken,
                  shape: BoxShape.circle,
                  border: Border.all(color: C.ink, width: 1.5),
                ),
                child: const Icon(Icons.remove_rounded, size: 16, color: C.inkSecondary),
              ),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(child: Text(s.notSuspiciousTitle, style: T.headline)),
                        const SizedBox(width: Sp.s),
                        Text(
                          s.penaltyPoints(Scoring.falseFlagPenalty),
                          style: T.footnote.copyWith(color: C.danger, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    if (seg.note != null) ...[
                      const SizedBox(height: Sp.xs),
                      Text(seg.note!.of(lang), style: T.callout.copyWith(fontSize: 15)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      case HintEvent(:final clue):
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: s.hint,
              child: const PopIn(from: 0.7, child: Icon(Icons.lightbulb_rounded, color: C.warning, size: 24)),
            ),
            const SizedBox(width: Sp.m),
            Expanded(child: Text(clue.hint.of(lang), style: T.headline)),
          ],
        );
      case RepeatEvent():
        return Text(s.alreadyChecked, style: T.callout);
      case null:
        if (!showIdleHint) return const SizedBox.shrink();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.touch_app_outlined, color: C.ink, size: 22),
            const SizedBox(width: Sp.m),
            // On a short phone the hint is kept to two lines so the evidence keeps its room.
            Expanded(
              child: Text(
                s.instructionIdle,
                maxLines: MediaQuery.sizeOf(context).height < 700 ? 2 : null,
                overflow: MediaQuery.sizeOf(context).height < 700 ? TextOverflow.ellipsis : null,
                style: T.callout.copyWith(color: C.ink),
              ),
            ),
          ],
        );
    }
  }
}

/// Shows a simulated link with the part that decides its real destination
/// picked out, so the player learns to read addresses from the right.
class _LinkAnatomy extends StatelessWidget {
  const _LinkAnatomy({required this.url, required this.domain});
  final String url;
  final String domain;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final i = url.indexOf(domain);
    final mono = T.footnote.copyWith(color: C.inkSecondary, height: 1.4);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Sp.m),
      decoration: BoxDecoration(
        color: C.sunken,
        borderRadius: BorderRadius.circular(R.s),
        border: Border.all(color: C.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.realDestination, style: T.caption),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              style: mono,
              children:
                  i < 0
                      ? [TextSpan(text: url)]
                      : [
                        TextSpan(text: url.substring(0, i)),
                        TextSpan(text: domain, style: mono.copyWith(color: C.danger, fontWeight: FontWeight.w700)),
                        TextSpan(text: url.substring(i + domain.length)),
                      ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.link_off_rounded, size: 14, color: C.inkSecondary),
              const SizedBox(width: 4),
              Expanded(child: Text(s.linkSimulated, style: T.caption)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Numbered evidence list, in the order found.
class _EvidenceList extends StatelessWidget {
  const _EvidenceList({required this.controller, required this.detailed});
  final InvestigationController controller;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final lang = context.app.lang;
    return Column(
      children: [
        for (final id in controller.foundOrder)
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EvidencePin(number: controller.numberOf(id), kind: controller.scamCase.clue(id).kind, size: 22),
                const SizedBox(width: Sp.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(controller.scamCase.clue(id).label.of(lang), style: T.subhead),
                      if (detailed) ...[
                        const SizedBox(height: 2),
                        Text(controller.scamCase.clue(id).explanation.of(lang), style: T.footnote),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _VerdictTile extends StatelessWidget {
  const _VerdictTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.selectedFill,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  /// The verdict's meaning tint when chosen: pale red for scam, pale green for legit.
  final Color selectedFill;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : Motion.fast,
          decoration: BoxDecoration(
            color: selected ? selectedFill : C.surface,
            borderRadius: BorderRadius.circular(R.button),
            border: Border.all(color: C.ink, width: selected ? Stroke.heavy : Stroke.line),
            boxShadow: selected ? const [BoxShadow(color: C.ink, offset: Stroke.shadow)] : const [],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(R.button),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AnimatedScale(
                          scale: selected ? 1.12 : 1,
                          duration: reduce ? Duration.zero : Motion.medium,
                          curve: Curves.easeOutBack,
                          child: Icon(icon, color: iconColor, size: 26),
                        ),
                        const Spacer(),
                        _RadioMark(selected: selected),
                      ],
                    ),
                    const SizedBox(height: Sp.m),
                    Text(title, style: T.title2),
                    const SizedBox(height: 2),
                    Text(subtitle, style: T.footnote),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return AnimatedContainer(
      duration: reduce ? Duration.zero : Motion.fast,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? C.ink : C.surface,
        border: Border.all(color: C.ink, width: Stroke.line),
      ),
      child: AnimatedSwitcher(
        duration: reduce ? Duration.zero : Motion.fast,
        transitionBuilder:
            (child, anim) =>
                ScaleTransition(scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack), child: child),
        child:
            selected
                ? const Icon(Icons.check_rounded, key: ValueKey('on'), size: 16, color: C.accent)
                : const SizedBox.shrink(key: ValueKey('off')),
      ),
    );
  }
}
