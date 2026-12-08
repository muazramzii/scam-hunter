import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/sound.dart';
import '../l10n/gen/app_localizations.dart';
import '../learn/tactics_section.dart';
import '../logic/progression.dart';
import '../logic/scoring.dart';
import '../mascot/celebration.dart';
import '../mascot/celebration_events.dart';
import '../mascot/celebration_widgets.dart';
import '../mascot/mascot_reactions.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../ui/components.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'briefing_screen.dart';
import 'investigation_screen.dart';

/// Timeline of the result's entrance, in milliseconds from opening.
abstract final class _At {
  static const outcome = 0;
  static const score = 90;
  static const stamp = 320; // after the page has arrived, before the score lands
  static const rewards = 180;
  static const breakdown = 270;
  static const rewardCount = 450; // XP and coins start rolling
  static const milestones = 1000; // level up, achievements, mission: after the score lands
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.scamCase,
    required this.result,
    required this.reward,
    required this.foundOrder,
  });

  final ScamCase scamCase;
  final CaseResult result;
  final RewardSummary reward;

  /// Clue ids in the order the player found them; their evidence numbers.
  final List<String> foundOrder;

  String _outcome(AppLocalizations s) {
    if (scamCase.isScam) return result.verdictCorrect ? s.outcomeCorrectScam : s.outcomeWrongScam;
    return result.verdictCorrect ? s.outcomeCorrectLegit : s.outcomeWrongLegit;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final lang = app.lang;
    final action = scamCase.actions[result.actionIndex];
    final best = scamCase.actions.firstWhere((a) => a.quality == ActionQuality.best);
    final missed = [
      for (final c in scamCase.clues)
        if (!foundOrder.contains(c.id)) c,
    ];
    final next = app.caseAfter(scamCase);
    final canGoNext = next != null && app.isUnlocked(next);
    final b = result.breakdown;
    final chapter = reward.chapterCompleted;
    final milestones = [
      if (chapter != null) (Icons.auto_stories_outlined, s.chapterComplete(chapter.number, chapter.title.of(lang))),
      if (reward.leveledUp)
        (Icons.trending_up_rounded, s.levelUp(reward.levelAfter, levelTitle(reward.levelAfter).of(lang))),
      for (final a in reward.newAchievements) (a.icon, s.achievementUnlocked(a.title.of(lang))),
      if (reward.missionCompleted) (Icons.today_outlined, s.missionDone),
    ];

    Widget at(int ms, Widget child) => Reveal(delay: Duration(milliseconds: ms), child: child);

    // What this result earns TILIK's cheer for. It plays once, after the stamp
    // and score have settled, in TILIK's own place beside the speech bubble.
    final celebrations = celebrationsFor(
      reward: reward,
      result: result,
      attempts: app.progressFor(scamCase).attempts,
      today: dateKey(DateTime.now()),
      lead: const Duration(milliseconds: _At.milestones + 600),
      riskyAction: action.quality == ActionQuality.bad,
    );
    final slotStrong = celebrations.isNotEmpty && celebrations.first.kind.strong;
    final slotWidth = math.min(slotStrong ? 150.0 : 128.0, MediaQuery.sizeOf(context).width * 0.36);

    // TILIK reacts to the biggest thing that just happened.
    final MascotReaction tilik;
    if (chapter != null) {
      tilik = mascotReactions[GameEvent.chapterCompleted]!.first;
    } else if (reward.leveledUp) {
      tilik = mascotReactions[GameEvent.levelUp]!.first;
    } else if (reward.newAchievements.isNotEmpty) {
      tilik = mascotReactions[GameEvent.achievementUnlocked]!.first;
    } else if (!result.verdictCorrect) {
      tilik = mascotReactions[GameEvent.verdictIncorrect]!.first;
    } else if (!scamCase.isScam) {
      // A genuine message correctly recognised: the check-mark pose.
      tilik = MascotReaction(TilikExpression.legitimate, mascotReactions[GameEvent.verdictCorrect]!.first.line);
    } else {
      tilik =
          mascotReactions[switch (action.quality) {
                ActionQuality.best => GameEvent.actionBest,
                ActionQuality.okay => GameEvent.actionOkay,
                ActionQuality.bad => GameEvent.actionBad,
              }]!
              .first;
    }

    // A cheering TILIK does not console: if the daily challenge is the only
    // thing to celebrate after a wrong verdict, the bubble speaks about that.
    final line =
        !result.verdictCorrect && celebrations.firstOrNull?.kind == CelebrationKind.dailyChallenge
            ? CelebrationKind.dailyChallenge.caption
            : tilik.line;

    final body = ListView(
      padding: const EdgeInsets.only(bottom: Sp.xl),
      children: [
        // Music for this screen: a one-off sting instead of the loop.
        const _ResultAudio(),
        if (result.verdictCorrect)
          _OnceAfter(delay: const Duration(milliseconds: 500), run: () => Fx.confetti(context)),
        // Outcome and score
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              at(
                _At.outcome,
                result.verdictCorrect
                    ? Row(
                      children: [
                        const AnimatedCheck(size: 22, delay: Duration(milliseconds: 150)),
                        const SizedBox(width: Sp.s),
                        Expanded(child: Semantics(header: true, child: Text(_outcome(s), style: T.title2))),
                      ],
                    )
                    // Not the verdict they chose: a small shake, never a penalty sound or red screen.
                    : Shake(
                      trigger: 1,
                      distance: 4,
                      child: Row(
                        children: [
                          const Icon(Icons.info_rounded, color: C.warning, size: 22),
                          const SizedBox(width: Sp.s),
                          Expanded(child: Semantics(header: true, child: Text(_outcome(s), style: T.title2))),
                        ],
                      ),
                    ),
              ),
              const SizedBox(height: Sp.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: at(
                      _At.score,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          // A perfect 100 is three digits wide: on a narrow phone the
                          // numeral scales down instead of overflowing the row.
                          Flexible(
                            flex: 3,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomLeft,
                              child: CountUp(
                                value: result.score,
                                from: 0,
                                style: T.numeral,
                                duration: const Duration(milliseconds: 900),
                                delay: const Duration(milliseconds: 120),
                              ),
                            ),
                          ),
                          const SizedBox(width: Sp.s),
                          Flexible(flex: 2, child: Text(s.scoreOutOf, style: T.callout)),
                        ],
                      ),
                    ),
                  ),
                  // The case's truth, stamped once: the game's signature moment.
                  Stamp(
                    scamCase.isScam ? s.stampScam : s.stampLegit,
                    color: scamCase.isScam ? C.dangerFill : C.successFill,
                    angle: -0.18,
                    size: 24,
                    slam: true,
                    slamDelay: const Duration(milliseconds: _At.stamp),
                    onLanded: () => Fx.stamp(context, scam: scamCase.isScam),
                  ),
                ],
              ),
              const SizedBox(height: Sp.l),
              at(
                _At.rewards,
                Wrap(
                  spacing: Sp.l,
                  runSpacing: Sp.xs,
                  children: [
                    CountUp(
                      value: reward.xpGained,
                      from: 0,
                      format: s.xpEarned,
                      delay: const Duration(milliseconds: _At.rewardCount),
                      style: T.title2.copyWith(fontSize: 18),
                    ),
                    if (reward.coinsGained > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CoinMark(size: 14),
                          const SizedBox(width: 5),
                          CountUp(
                            value: reward.coinsGained,
                            from: 0,
                            format: s.coinsEarned,
                            delay: const Duration(milliseconds: _At.rewardCount + 120),
                            style: T.title2.copyWith(fontSize: 18),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (!reward.firstClear && reward.xpGained == 0) ...[
                const SizedBox(height: Sp.xs),
                Text(s.noNewXp, style: T.footnote),
              ],
              // Level up, achievements and the daily mission arrive after the score
              // settles, with one reward chime as they appear.
              if (milestones.isNotEmpty)
                _OnceAfter(
                  delay: const Duration(milliseconds: _At.milestones),
                  // One sound for the biggest milestone, never a pile of them.
                  run: () {
                    if (chapter != null) {
                      Fx.chapterUnlock(context);
                    } else if (reward.leveledUp) {
                      Fx.levelUp(context);
                    } else if (reward.newAchievements.isNotEmpty) {
                      Fx.achievement(context);
                    } else {
                      Fx.reward(context);
                    }
                  },
                ),
              for (final (i, line) in milestones.indexed) ...[
                const SizedBox(height: Sp.s),
                Reveal(
                  delay: Duration(milliseconds: _At.milestones + i * 140),
                  offset: const Offset(0, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PopIn(
                        delay: Duration(milliseconds: _At.milestones + i * 140),
                        child: Icon(line.$1, size: 18, color: C.ink),
                      ),
                      const SizedBox(width: Sp.s),
                      Expanded(child: Text(line.$2, style: T.footnote.copyWith(color: C.ink))),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Sp.l),
        // TILIK: a short reaction beside the result, never in the way of it.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
          child: at(
            _At.breakdown,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (celebrations.isEmpty)
                  TilikView(expression: tilik.expression, height: 88, animateIn: true)
                else
                  CelebrationSlot(width: slotWidth),
                const SizedBox(width: Sp.s),
                Expanded(child: SpeechBubble(speaker: s.tilikName, text: line.of(lang))),
              ],
            ),
          ),
        ),
        if (tilik.voice != null)
          _OnceAfter(delay: const Duration(milliseconds: _At.stamp + 800), run: () => Fx.voice(context, tilik.voice!)),
        const SizedBox(height: Sp.xl),
        at(
          _At.breakdown,
          GroupedSection(
            children: [
              _ScoreRow(s.breakdownEvidence, '${b.evidence}/${Scoring.evidenceMax}'),
              _ScoreRow(s.breakdownVerdict, '${b.verdict}/${Scoring.verdictPoints}'),
              _ScoreRow(s.breakdownAction, '${b.action}/${Scoring.bestActionPoints}'),
              if (b.penalty > 0) _ScoreRow(s.breakdownDeductions, '−${b.penalty}', color: C.danger),
            ],
          ),
        ),

        // Why
        SectionHeading(s.why),
        _Para(scamCase.verdictExplanation.of(lang)),

        // Which manipulation tactics the case used, from the case's own tags.
        TacticsSection(scamCase: scamCase),

        // Evidence, numbered as it was marked; missed clues keep the pin shape, empty.
        if (foundOrder.isNotEmpty) ...[
          SectionHeading(
            s.whatYouFound,
            trailing: Text(
              '${foundOrder.length}/${scamCase.clues.length}',
              style: T.footnote.copyWith(fontFeatures: T.tabular),
            ),
          ),
          for (final (i, id) in foundOrder.indexed)
            _ClueItem(
              clue: scamCase.clue(id),
              lead: EvidencePin(number: i + 1, kind: scamCase.clue(id).kind, size: 22),
            ),
        ],
        if (missed.isNotEmpty) ...[
          SectionHeading(s.whatYouMissed),
          for (final c in missed)
            _ClueItem(clue: c, lead: EvidencePin(number: 0, kind: c.kind, size: 22, missed: true)),
        ],

        // Action
        SectionHeading(s.yourAction),
        _ActionItem(option: action),
        if (action.quality != ActionQuality.best) ...[
          SectionHeading(s.bestAction, padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, Sp.m)),
          _ActionItem(option: best),
        ],

        // Lesson: one habit to keep, then the rest quietly.
        SectionHeading(s.safetyLesson),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.shield_outlined, size: 22, color: C.ink),
              ),
              const SizedBox(width: Sp.m),
              Expanded(child: Text(scamCase.tips.first.of(lang), style: T.headline)),
            ],
          ),
        ),
        if (scamCase.tips.length > 1) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, Sp.s),
            child: Text(s.alsoRemember, style: T.subhead.copyWith(color: C.inkSecondary)),
          ),
          for (final tip in scamCase.tips.skip(1))
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.s),
              child: Text(tip.of(lang), style: T.callout.copyWith(fontSize: 15)),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, 0),
          child: Text(s.disclaimer, style: T.footnote),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: s.backHome,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(scamCase.title.of(lang), overflow: TextOverflow.ellipsis),
      ),
      body: Stack(
        children: [
          // A short, quiet burst for a correctly solved case. It starts below the
          // verdict line and only falls, behind the score, so the outcome stays
          // readable. Never blocks touches.
          if (result.verdictCorrect) const Positioned(left: 0, right: 0, top: 64, height: 420, child: ConfettiBurst()),
          body,
          // Outside the list, so scrolling cannot remove it.
          _CelebrationTrigger(events: celebrations),
        ],
      ),
      bottomNavigationBar: BottomActions(
        showDivider: true,
        children: [
          AttentionPulse(
            child: PrimaryButton(
              label: canGoNext ? s.nextCase : s.continueLabel,
              icon: canGoNext ? Icons.arrow_forward_rounded : null,
              onPressed: () {
                Fx.tap(context);
                if (canGoNext) {
                  Navigator.of(context).pushReplacement(appRoute(context, BriefingScreen(scamCase: next)));
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          const SizedBox(height: Sp.xs),
          TextButton(
            onPressed:
                () => Navigator.of(context).pushReplacement(appRoute(context, InvestigationScreen(scamCase: scamCase))),
            child: Text(s.tryAgain),
          ),
        ],
      ),
    );
  }
}

class _Para extends StatelessWidget {
  const _Para(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.gutter), child: Text(text, style: T.body));
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.l, vertical: 13),
      child: Row(
        children: [
          Expanded(child: Text(label, style: T.body.copyWith(fontSize: 16))),
          Text(
            value,
            style: T.body.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: color, fontFeatures: T.tabular),
          ),
        ],
      ),
    );
  }
}

class _ClueItem extends StatelessWidget {
  const _ClueItem({required this.clue, required this.lead});
  final Clue clue;
  final Widget lead;

  @override
  Widget build(BuildContext context) {
    final lang = context.app.lang;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: lead),
          const SizedBox(width: Sp.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(clue.label.of(lang), style: T.headline.copyWith(fontSize: 16)),
                const SizedBox(height: 3),
                Text(clue.explanation.of(lang), style: T.callout.copyWith(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({required this.option});
  final ActionOption option;

  @override
  Widget build(BuildContext context) {
    final lang = context.app.lang;
    final (color, icon) = switch (option.quality) {
      ActionQuality.best => (C.success, Icons.check_circle_rounded),
      ActionQuality.okay => (C.warning, Icons.remove_circle_rounded),
      ActionQuality.bad => (C.danger, Icons.cancel_rounded),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: Sp.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The mark carries the verdict; the action itself reads as plain text.
                Text(option.text.of(lang), style: T.body.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text(option.feedback.of(lang), style: T.callout.copyWith(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hands this result's celebrations to the controller once, when the screen opens.
/// The controller ignores any it has already accepted, so a rebuild or coming back
/// to the same result cannot play it again. Closing the screen drops what is left.
class _CelebrationTrigger extends StatefulWidget {
  const _CelebrationTrigger({required this.events});
  final List<CelebrationEvent> events;

  @override
  State<_CelebrationTrigger> createState() => _CelebrationTriggerState();
}

class _CelebrationTriggerState extends State<_CelebrationTrigger> {
  CelebrationController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller = context.appRead.celebrations..enqueue(widget.events);
    });
  }

  @override
  void dispose() {
    final c = _controller;
    if (c != null) scheduleMicrotask(c.cancel);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Switches the music to the result screen's scene and plays the sting once.
/// It owns its scene, so it is released correctly whichever screen is built or
/// disposed first when the route changes.
class _ResultAudio extends StatefulWidget {
  const _ResultAudio();

  @override
  State<_ResultAudio> createState() => _ResultAudioState();
}

class _ResultAudioState extends State<_ResultAudio> {
  @override
  void initState() {
    super.initState();
    Sound.instance.enterScene(this, MusicScene.quiet);
    Sound.instance.sting();
  }

  @override
  void dispose() {
    Sound.instance.leaveScene(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Runs [run] once, [delay] after first appearing. Driven by the page's own
/// ticker (no timer), so it pauses with the page and never fires after it closes.
class _OnceAfter extends StatefulWidget {
  const _OnceAfter({required this.delay, required this.run});
  final Duration delay;
  final VoidCallback run;

  @override
  State<_OnceAfter> createState() => _OnceAfterState();
}

class _OnceAfterState extends State<_OnceAfter> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c =
        AnimationController(vsync: this, duration: widget.delay)
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed && mounted) widget.run();
          })
          ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
