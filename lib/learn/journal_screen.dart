import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../models/case_model.dart';
import '../screens/briefing_screen.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/tokens.dart';
import 'tactics_section.dart';

/// Every case the player has finished, with what they found and decided. The
/// details come from the last attempt, which is saved as ids and numbers only,
/// so the journal reads correctly in either language.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final done = [
      for (final c in allCases)
        if (app.progressFor(c).completed) c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.journalTitle)),
      body:
          done.isEmpty
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(Sp.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const TilikView(expression: TilikExpression.idle, height: 110),
                      const SizedBox(height: Sp.l),
                      Text(s.journalEmpty, style: T.body, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              )
              : ListView(
                padding: const EdgeInsets.only(bottom: Sp.xxl),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.s),
                    child: Text(s.journalCount(done.length), style: T.footnote),
                  ),
                  for (final (i, c) in done.indexed) ...[
                    if (i > 0) const Hairline(indent: Sp.gutter + 60),
                    _JournalRow(scamCase: c),
                  ],
                ],
              ),
    );
  }
}

class _JournalRow extends StatelessWidget {
  const _JournalRow({required this.scamCase});
  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final p = app.progressFor(scamCase);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () {
          Fx.tap(context);
          Navigator.of(context).push(appRoute(context, JournalEntryScreen(scamCase: scamCase)));
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, Sp.l),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.surface,
                  borderRadius: BorderRadius.circular(R.m),
                  border: Border.all(color: C.ink, width: Stroke.line),
                ),
                child: Text(caseNo(scamCase.number), style: T.stat.copyWith(fontSize: 22)),
              ),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scamCase.title.of(app.lang), style: T.title2.copyWith(fontSize: 18)),
                    const SizedBox(height: 3),
                    Text(
                      '${s.journalBest}: ${p.bestScore} · ${s.journalAttempts(p.attempts)}',
                      style: T.footnote.copyWith(fontFeatures: T.tabular),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: C.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// One case in full: score, verdict, the action chosen, clues found and missed,
/// what went wrong and why, and the lesson to keep.
class JournalEntryScreen extends StatelessWidget {
  const JournalEntryScreen({super.key, required this.scamCase});
  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final lang = app.lang;
    final c = scamCase;
    final p = app.progressFor(c);
    final last = p.last;
    final best = c.actions.firstWhere((a) => a.quality == ActionQuality.best);
    final found =
        last == null
            ? <Clue>[]
            : [
              for (final id in last.foundClueIds)
                if (c.clues.any((x) => x.id == id)) c.clue(id),
            ];
    final missed = [
      for (final x in c.clues)
        if (!found.contains(x)) x,
    ];
    final chosen =
        last != null && last.actionIndex >= 0 && last.actionIndex < c.actions.length
            ? c.actions[last.actionIndex]
            : null;

    Widget stat(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: Sp.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: T.callout)),
          Text(value, style: T.headline.copyWith(fontFeatures: T.tabular)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(s.caseNumber(caseNo(c.number)))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xxl),
        children: [
          LargeTitle(c.title.of(lang), padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.m)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
            child: Column(
              children: [
                stat(s.journalBest, '${p.bestScore}'),
                if (last != null) stat(s.journalLast, '${last.score}'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    last != null && last.score < p.bestScore
                        ? '${s.journalAttempts(p.attempts)} · ${s.journalHigher}'
                        : s.journalAttempts(p.attempts),
                    style: T.footnote,
                  ),
                ),
              ],
            ),
          ),
          if (last == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, 0),
              child: InkPanel(
                color: C.accentSoft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 22, color: C.ink),
                    const SizedBox(width: Sp.m),
                    Expanded(child: Text(s.journalNoDetails, style: T.callout.copyWith(color: C.ink))),
                  ],
                ),
              ),
            )
          else ...[
            SectionHeading(s.journalVerdict),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    last.verdictCorrect ? Icons.check_circle_rounded : Icons.info_rounded,
                    size: 22,
                    color: last.verdictCorrect ? C.success : C.warning,
                  ),
                  const SizedBox(width: Sp.m),
                  Expanded(child: Text(last.verdictCorrect ? s.verdictRight : s.verdictWrong, style: T.headline)),
                ],
              ),
            ),
            if (!last.verdictCorrect) ...[SectionHeading(s.journalMistake), _Para(c.verdictExplanation.of(lang))],
            SectionHeading(s.yourAction),
            if (chosen != null) ...[
              _Para(chosen.text.of(lang), strong: true),
              const SizedBox(height: Sp.s),
              _Para(chosen.feedback.of(lang)),
            ],
            if (chosen != null && chosen.quality != ActionQuality.best) ...[
              SectionHeading(s.bestAction),
              _Para(best.text.of(lang), strong: true),
              const SizedBox(height: Sp.s),
              _Para(best.feedback.of(lang)),
            ],
            SectionHeading(
              s.whatYouFound,
              trailing: Text('${found.length}/${c.clues.length}', style: T.footnote.copyWith(fontFeatures: T.tabular)),
            ),
            if (found.isEmpty) _Para(s.noEvidenceYet),
            for (final (i, x) in found.indexed) _ClueRow(clue: x, number: i + 1),
            if (missed.isNotEmpty) ...[
              SectionHeading(s.whatYouMissed),
              for (final x in missed) _ClueRow(clue: x, number: 0, missed: true),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, 0),
              child: Text('${s.journalDecoys(last.falseFlags)} · ${s.journalHints(last.hintsUsed)}', style: T.footnote),
            ),
          ],
          if (last == null) ...[
            SectionHeading(s.journalShowAll),
            for (final x in c.clues) _ClueRow(clue: x, number: 0, missed: true),
          ],
          SectionHeading(s.why),
          _Para(c.verdictExplanation.of(lang)),
          TacticsSection(scamCase: c),
          SectionHeading(s.journalLessons),
          for (final tip in c.tips)
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.shield_outlined, size: 20, color: C.ink),
                  ),
                  const SizedBox(width: Sp.m),
                  Expanded(child: Text(tip.of(lang), style: T.callout.copyWith(color: C.ink))),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, 0),
            child: SecondaryButton(
              label: s.journalOpen,
              icon: Icons.replay_rounded,
              onPressed: () {
                Fx.tap(context);
                Navigator.of(context).push(appRoute(context, BriefingScreen(scamCase: c)));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Para extends StatelessWidget {
  const _Para(this.text, {this.strong = false});
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
    child: Text(text, style: strong ? T.headline : T.body),
  );
}

class _ClueRow extends StatelessWidget {
  const _ClueRow({required this.clue, required this.number, this.missed = false});
  final Clue clue;
  final int number;
  final bool missed;

  @override
  Widget build(BuildContext context) {
    final lang = context.app.lang;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EvidencePin(number: number, kind: clue.kind, size: 22, missed: missed),
          const SizedBox(width: Sp.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(clue.label.of(lang), style: T.subhead),
                const SizedBox(height: 2),
                Text(clue.explanation.of(lang), style: T.footnote),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
