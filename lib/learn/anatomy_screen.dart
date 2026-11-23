import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'tactics.dart';

/// The eight ways scammers steer feelings, each with a fictional example and the
/// cases of this game where it appears (taken from the cases' own tactic data).
class AnatomyScreen extends StatelessWidget {
  const AnatomyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    return Scaffold(
      appBar: AppBar(title: Text(s.anatomyTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const TilikView(expression: TilikExpression.suspicious, height: 84),
                const SizedBox(width: Sp.s),
                Expanded(child: SpeechBubble(speaker: s.tilikName, text: s.anatomyIntro)),
              ],
            ),
          ),
          for (final (i, t) in Tactic.values.indexed) ...[
            if (i > 0) const Hairline(indent: Sp.gutter),
            _TacticEntry(tactic: t),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, 0),
            child: Text(tacticsCaution.of(lang), style: T.footnote),
          ),
        ],
      ),
    );
  }
}

class _TacticEntry extends StatelessWidget {
  const _TacticEntry({required this.tactic});
  final Tactic tactic;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final cases = [
      for (final c in allCases)
        if (c.tacticClues.containsKey(tactic)) c,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, Sp.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(tactic.icon, size: 24, color: C.ink),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(tactic.name.of(lang), style: T.title2.copyWith(fontSize: 19)),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.s),
          Text(tactic.summary.of(lang), style: T.body),
          const SizedBox(height: Sp.m),
          Container(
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
                Text(s.anatomyExample, style: T.caption),
                const SizedBox(height: 2),
                Text(tactic.example.of(lang), style: T.callout.copyWith(color: C.ink, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          const SizedBox(height: Sp.m),
          Text(s.tacticWhy, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
          Text(tactic.why.of(lang), style: T.callout.copyWith(fontSize: 15)),
          const SizedBox(height: Sp.s),
          Text(s.tacticSpot, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
          Text(tactic.spot.of(lang), style: T.callout.copyWith(fontSize: 15)),
          const SizedBox(height: Sp.s),
          Text(
            cases.isEmpty
                ? s.anatomyNone
                : s.anatomyCases(cases.map((c) => '${caseNo(c.number)} ${c.title.of(lang)}').join(', ')),
            style: T.footnote,
          ),
        ],
      ),
    );
  }
}
