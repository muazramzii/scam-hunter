import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../logic/investigation.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import '../ui/verdict_choice.dart';
import '../widgets/evidence.dart';
import 'challenge.dart';

/// One round, built from a case the player has already solved.
class QuickScanRound {
  const QuickScanRound(this.scamCase, this.actionOrder);

  final ScamCase scamCase;

  /// Indexes into [ScamCase.actions]: the best action plus up to two others.
  final List<int> actionOrder;

  int get bestIndex => scamCase.actions.indexWhere((a) => a.quality == ActionQuality.best);
}

/// Picks up to [count] rounds from the solved cases. A genuine message is always
/// included when the player has solved one, so "everything is a scam" is never
/// the right strategy. Pure and seedable, so it can be tested.
List<QuickScanRound> pickQuickScanRounds(List<ScamCase> solved, math.Random random, {int count = 3}) {
  if (solved.isEmpty) return const [];
  final pool = [...solved]..shuffle(random);
  final picks = pool.take(math.min(count, pool.length)).toList();
  final legit = solved.where((c) => !c.isScam).toList();
  if (legit.isNotEmpty && picks.every((c) => c.isScam)) {
    picks[picks.length - 1] = legit[random.nextInt(legit.length)];
  }
  return [
    for (final c in picks)
      () {
        final best = c.actions.indexWhere((a) => a.quality == ActionQuality.best);
        final others = [
          for (var i = 0; i < c.actions.length; i++)
            if (i != best) i,
        ]..shuffle(random);
        return QuickScanRound(c, [best, ...others.take(2)]..shuffle(random));
      }(),
  ];
}

/// Whether the player has solved enough to take the Detective Challenge: at
/// least two cases, one of them a genuine message, so the mix is always honest.
bool challengeUnlocked(List<ScamCase> solved) => solved.length >= 2 && solved.any((c) => !c.isScam);

enum ScanMode { quick, challenge }

/// Quick Scan (three revision rounds) and the Detective Challenge (five cases,
/// full evidence, saved score and streak). Both ask "scam or genuine?" and
/// "what is the safest action?". There is no timer, and neither gives XP or
/// coins, so guessing quickly cannot be rewarded and progression is untouched.
class QuickScanScreen extends StatefulWidget {
  const QuickScanScreen({super.key, this.mode = ScanMode.quick, this.random});

  final ScanMode mode;

  /// Injected by tests for a predictable order.
  final math.Random? random;

  @override
  State<QuickScanScreen> createState() => _QuickScanScreenState();
}

class _QuickScanScreenState extends State<QuickScanScreen> {
  late final List<QuickScanRound> _rounds;
  final List<RoundOutcome> _outcomes = [];
  int _index = 0;
  bool? _verdictScam;
  int? _action;
  bool _revealed = false;
  bool _summary = false;
  bool _ready = false;
  late bool _intro = _challenge;
  bool _newBest = false;
  ChallengeResult? _result;

  bool get _challenge => widget.mode == ScanMode.challenge;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final app = context.appRead;
    final solved = [
      for (final c in allCases)
        if (app.progressFor(c).completed) c,
    ];
    _rounds =
        _challenge && !challengeUnlocked(solved)
            ? const []
            : pickQuickScanRounds(solved, widget.random ?? math.Random(), count: _challenge ? 5 : 3);
  }

  QuickScanRound get _round => _rounds[_index];

  void _check() {
    final app = context.appRead;
    final outcome = RoundOutcome(
      verdictCorrect: _verdictScam == _round.scamCase.isScam,
      actionBest: _action == _round.bestIndex,
    );
    _outcomes.add(outcome);
    if (!_challenge) {
      app.recordQuickScanRound(verdictCorrect: outcome.verdictCorrect, actionBest: outcome.actionBest);
    }
    outcome.verdictCorrect ? Fx.celebrate(context) : Fx.gentle(context);
    setState(() => _revealed = true);
  }

  void _next() {
    Fx.tap(context);
    if (_index + 1 >= _rounds.length) {
      final app = context.appRead;
      if (_challenge) {
        _result = scoreChallenge(_outcomes);
        _newBest = app.recordChallenge(_result!);
      } else {
        app.completeQuickScanSession();
      }
      setState(() => _summary = true);
      return;
    }
    setState(() {
      _index++;
      _verdictScam = null;
      _action = null;
      _revealed = false;
    });
  }

  void _again() {
    Fx.tap(context);
    Navigator.of(context).pushReplacement(appRoute(context, QuickScanScreen(mode: widget.mode, random: widget.random)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(title: Text(_challenge ? s.challengeTitle : s.quickScanTitle)),
      body:
          _rounds.isEmpty
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(Sp.xl),
                  child: Text(
                    _challenge ? s.challengeLocked : s.quickScanLocked,
                    style: T.body,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
              : _summary
              ? _buildSummary(context)
              : _intro
              ? _buildIntro(context)
              : _buildRound(context),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final s = context.s;
    final stats = context.app.challenge;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.xl),
            children: [
              Semantics(header: true, child: Text(s.challengeTitle, style: T.title1)),
              const SizedBox(height: Sp.l),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const TilikView(expression: TilikExpression.hint, height: 120, animateIn: true),
                  const SizedBox(width: Sp.s),
                  Expanded(child: SpeechBubble(speaker: s.tilikName, text: s.challengeIntroTilik)),
                ],
              ),
              const SizedBox(height: Sp.xl),
              Text(s.challengeSub, style: T.body),
              const SizedBox(height: Sp.m),
              Text(s.challengeRules, style: T.callout),
              if (stats.runs > 0) ...[
                const SizedBox(height: Sp.l),
                Text(
                  '${s.challengeBest(stats.bestPercent)} · ${s.challengeStreak(stats.bestStreak)}',
                  style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                ),
                Text(s.challengeRuns(stats.runs), style: T.footnote),
              ],
              const SizedBox(height: Sp.l),
              Text(s.challengeNoRewards, style: T.footnote),
            ],
          ),
        ),
        BottomActions(
          showDivider: true,
          children: [
            PrimaryButton(
              label: s.challengeStart,
              icon: Icons.arrow_forward_rounded,
              onPressed: () {
                Fx.confirm(context);
                setState(() => _intro = false);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRound(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final c = _round.scamCase;
    final ready = _verdictScam != null && _action != null;
    final reduce = reducedMotion(context);
    final total = _rounds.length;
    final artifacts = _challenge ? c.artifacts : [c.artifacts.first];
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: Sp.xl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _challenge ? s.challengeRound(_index + 1, total) : s.quickScanRound(_index + 1, total),
                      style: T.footnote,
                    ),
                    const SizedBox(height: Sp.s),
                    SegmentedProgress(total: total, filled: _index + (_revealed ? 1 : 0)),
                  ],
                ),
              ),
              const Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
              // The evidence is read-only: this is a look, not an investigation.
              InvestigationScope(
                controller: InvestigationController(c),
                lang: lang,
                onSegTap: (_) {},
                child: Column(
                  children: [
                    for (final (i, a) in artifacts.indexed) ...[
                      if (i > 0) const Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
                      if (artifacts.length > 1)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, Sp.s),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              a.tabLabel.of(lang),
                              style: T.subhead.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ArtifactView(a),
                    ],
                  ],
                ),
              ),
              const Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
              SectionHeading(s.verdictQuestion),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
                child: VerdictChoice(
                  value: _verdictScam,
                  enabled: !_revealed,
                  onChanged: (v) {
                    Fx.tap(context);
                    setState(() => _verdictScam = v);
                  },
                ),
              ),
              SectionHeading(s.actionQuestion),
              GroupedSection(
                dividerIndent: Sp.l + 28 + Sp.m,
                children: [
                  for (final i in _round.actionOrder)
                    Semantics(
                      selected: _action == i,
                      inMutuallyExclusiveGroup: true,
                      child: GroupedRow(
                        title: c.actions[i].text.of(lang),
                        leading: _Radio(selected: _action == i),
                        showChevron: false,
                        onTap:
                            _revealed
                                ? null
                                : () {
                                  Fx.tap(context);
                                  setState(() => _action = i);
                                },
                      ),
                    ),
                ],
              ),
              if (_revealed)
                Reveal(
                  enabled: !reduce,
                  child: _Reveal(
                    round: _round,
                    verdictScam: _verdictScam!,
                    action: _action!,
                    outcome: _outcomes.last,
                    showPoints: _challenge,
                  ),
                ),
            ],
          ),
        ),
        BottomActions(
          showDivider: true,
          children: [
            if (!_revealed)
              PrimaryButton(label: s.quickScanCheck, onPressed: ready ? _check : null)
            else
              PrimaryButton(label: _index + 1 >= total ? s.quickScanFinish : s.quickScanNext, onPressed: _next),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final s = context.s;
    final app = context.app;
    final r = _result;
    final clean = _outcomes.where((o) => o.perfect).length;
    final mood =
        r == null
            ? TilikExpression.happy
            : r.percent >= 80
            ? TilikExpression.celebrating
            : r.percent >= 50
            ? TilikExpression.happy
            : TilikExpression.encouraging;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.xl),
            children: [
              Semantics(
                header: true,
                child: Text(_challenge ? s.challengeSummary : s.quickScanSummary, style: T.title1),
              ),
              const SizedBox(height: Sp.l),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TilikView(expression: mood, height: 110, animateIn: true),
                  const SizedBox(width: Sp.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            CountUp(value: r?.points ?? clean, from: 0, style: T.numeral),
                            const SizedBox(width: Sp.s),
                            Text('/ ${r?.maxPoints ?? _rounds.length}', style: T.title2),
                          ],
                        ),
                        Text(
                          r == null
                              ? s.quickScanResult(clean, _rounds.length)
                              : s.challengeScore(r.points, r.maxPoints),
                          style: T.callout.copyWith(color: C.ink),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sp.l),
              if (r != null) ...[
                if (_newBest) Text(s.challengeNewBest, style: T.headline),
                Text(s.challengeBest(app.challenge.bestPercent), style: T.headline),
                const SizedBox(height: Sp.xs),
                Text(s.challengeStreak(app.challenge.bestStreak), style: T.callout),
                Text(s.challengeRuns(app.challenge.runs), style: T.callout),
                const SizedBox(height: Sp.xl),
                Text(s.challengeNoRewards, style: T.footnote),
              ] else ...[
                Text(s.quickScanStreak(app.quickScan.bestStreak), style: T.headline),
                const SizedBox(height: Sp.xs),
                Text(s.quickScanSessions(app.quickScan.sessions), style: T.callout),
                const SizedBox(height: Sp.xl),
                Text(s.quickScanNoXp, style: T.footnote),
              ],
            ],
          ),
        ),
        BottomActions(
          showDivider: true,
          children: [
            PrimaryButton(label: _challenge ? s.challengeAgain : s.quickScanAgain, onPressed: _again),
            const SizedBox(height: Sp.xs),
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(s.storyDone)),
          ],
        ),
      ],
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? C.ink : C.surface,
      border: Border.all(color: C.ink, width: Stroke.line),
    ),
    child: selected ? const Icon(Icons.check_rounded, size: 16, color: C.accent) : null,
  );
}

/// What the player got right, why, and the safest action with one habit.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.round,
    required this.verdictScam,
    required this.action,
    required this.outcome,
    required this.showPoints,
  });
  final QuickScanRound round;
  final bool verdictScam;
  final int action;
  final RoundOutcome outcome;
  final bool showPoints;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final c = round.scamCase;
    Widget line(bool ok, String text) => Padding(
      padding: const EdgeInsets.only(bottom: Sp.s),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.info_rounded, size: 20, color: ok ? C.success : C.warning),
          const SizedBox(width: Sp.s),
          Expanded(child: Text(text, style: T.headline)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(outcome.verdictCorrect, outcome.verdictCorrect ? s.verdictRight : s.verdictWrong),
          line(outcome.actionBest, outcome.actionBest ? s.actionRight : s.actionWrong),
          if (showPoints) Text(s.challengePoints(outcome.points), style: T.footnote.copyWith(fontFeatures: T.tabular)),
          const SizedBox(height: Sp.s),
          Text(c.verdictExplanation.of(lang), style: T.body),
          if (!outcome.actionBest) ...[
            const SizedBox(height: Sp.m),
            Text(s.bestAction, style: T.subhead.copyWith(color: C.inkSecondary)),
            const SizedBox(height: Sp.xs),
            Text(c.actions[round.bestIndex].text.of(lang), style: T.callout.copyWith(color: C.ink)),
          ],
          const SizedBox(height: Sp.l),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_outlined, size: 22, color: C.ink),
              const SizedBox(width: Sp.m),
              Expanded(child: Text(c.tips.first.of(lang), style: T.headline)),
            ],
          ),
        ],
      ),
    );
  }
}
