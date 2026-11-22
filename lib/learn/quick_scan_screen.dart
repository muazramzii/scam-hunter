import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../logic/investigation.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/motion.dart';
import '../ui/tokens.dart';
import '../widgets/evidence.dart';

/// One round of Quick Scan, built from a case the player has already solved.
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
        final others = [for (var i = 0; i < c.actions.length; i++) if (i != best) i]..shuffle(random);
        return QuickScanRound(c, [best, ...others.take(2)]..shuffle(random));
      }(),
  ];
}

/// A short revision activity: three rounds of "scam or genuine?" and "what is
/// the safest action?". There is no timer, and nothing here gives XP or coins,
/// so quick guessing cannot be rewarded and progression is untouched.
class QuickScanScreen extends StatefulWidget {
  const QuickScanScreen({super.key, this.random});

  /// Injected by tests for a predictable order.
  final math.Random? random;

  @override
  State<QuickScanScreen> createState() => _QuickScanScreenState();
}

class _QuickScanScreenState extends State<QuickScanScreen> {
  late final List<QuickScanRound> _rounds;
  int _index = 0;
  bool? _verdictScam;
  int? _action;
  bool _revealed = false;
  bool _summary = false;
  int _clean = 0;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final app = context.appRead;
    _rounds = pickQuickScanRounds(
      [for (final c in allCases) if (app.progressFor(c).completed) c],
      widget.random ?? math.Random(),
    );
  }

  QuickScanRound get _round => _rounds[_index];

  void _check() {
    final app = context.appRead;
    final verdictOk = _verdictScam == _round.scamCase.isScam;
    final actionOk = _action == _round.bestIndex;
    if (verdictOk && actionOk) _clean++;
    app.recordQuickScanRound(verdictCorrect: verdictOk, actionBest: actionOk);
    verdictOk ? Fx.celebrate(context) : Fx.gentle(context);
    setState(() => _revealed = true);
  }

  void _next() {
    Fx.tap(context);
    if (_index + 1 >= _rounds.length) {
      context.appRead.completeQuickScanSession();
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
    Navigator.of(context).pushReplacement(appRoute(context, QuickScanScreen(random: widget.random)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(title: Text(s.quickScanTitle)),
      body: _rounds.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(Sp.xl), child: Text(s.quickScanLocked, style: T.body)))
          : _summary
              ? _buildSummary(context)
              : _buildRound(context),
    );
  }

  Widget _buildRound(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final c = _round.scamCase;
    final ready = _verdictScam != null && _action != null;
    final reduce = reducedMotion(context);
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
                    Text(s.quickScanRound(_index + 1, _rounds.length), style: T.footnote),
                    const SizedBox(height: Sp.s),
                    SegmentedProgress(total: _rounds.length, filled: _index + (_revealed ? 1 : 0)),
                  ],
                ),
              ),
              const Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
              // The evidence is read-only: this is a quick look, not an investigation.
              InvestigationScope(
                controller: InvestigationController(c),
                lang: lang,
                onSegTap: (_) {},
                child: ArtifactView(c.artifacts.first),
              ),
              const Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
              SectionHeading(s.verdictQuestion),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
                child: SegmentedControl<bool>(
                  options: [(true, s.verdictScam), (false, s.verdictLegit)],
                  value: _verdictScam ?? !c.isScam && false,
                  onChanged: _revealed
                      ? (_) {}
                      : (v) {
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
                        onTap: _revealed
                            ? null
                            : () {
                                Fx.tap(context);
                                setState(() => _action = i);
                              },
                      ),
                    ),
                ],
              ),
              if (_revealed) ...[
                Reveal(enabled: !reduce, child: _Reveal(round: _round, verdictScam: _verdictScam!, action: _action!)),
              ],
            ],
          ),
        ),
        BottomActions(
          showDivider: true,
          children: [
            if (!_revealed)
              PrimaryButton(label: s.quickScanCheck, onPressed: ready ? _check : null)
            else
              PrimaryButton(label: _index + 1 >= _rounds.length ? s.quickScanFinish : s.quickScanNext, onPressed: _next),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final s = context.s;
    final stats = context.app.quickScan;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.xl),
            children: [
              Semantics(header: true, child: Text(s.quickScanSummary, style: T.title1)),
              const SizedBox(height: Sp.l),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  CountUp(value: _clean, from: 0, style: T.numeral),
                  const SizedBox(width: Sp.s),
                  Expanded(child: Text(s.quickScanResult(_clean, _rounds.length), style: T.callout.copyWith(color: C.ink))),
                ],
              ),
              const SizedBox(height: Sp.l),
              Text(s.quickScanStreak(stats.bestStreak), style: T.headline),
              const SizedBox(height: Sp.xs),
              Text(s.quickScanSessions(stats.sessions), style: T.callout),
              const SizedBox(height: Sp.xl),
              Text(s.quickScanNoXp, style: T.footnote),
            ],
          ),
        ),
        BottomActions(
          showDivider: true,
          children: [
            PrimaryButton(label: s.quickScanAgain, onPressed: _again),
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
  const _Reveal({required this.round, required this.verdictScam, required this.action});
  final QuickScanRound round;
  final bool verdictScam;
  final int action;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final c = round.scamCase;
    final verdictOk = verdictScam == c.isScam;
    final actionOk = action == round.bestIndex;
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
          line(verdictOk, verdictOk ? s.verdictRight : s.verdictWrong),
          line(actionOk, actionOk ? s.actionRight : s.actionWrong),
          const SizedBox(height: Sp.s),
          Text(c.verdictExplanation.of(lang), style: T.body),
          if (!actionOk) ...[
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
