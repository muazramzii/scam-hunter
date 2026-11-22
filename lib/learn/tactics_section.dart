import 'package:flutter/material.dart';

import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'tactics.dart';

/// The manipulation tactics of one case: how each appeared (taken from the
/// case's own clues), why it works on people, and how to spot it in real life.
/// Used on the result screen and in the Evidence Journal.
class TacticsSection extends StatelessWidget {
  const TacticsSection({super.key, required this.scamCase});

  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final entries = scamCase.tacticClues.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(s.anatomyCase),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_outline_rounded, size: 22, color: C.success),
                const SizedBox(width: Sp.m),
                Expanded(child: Text(noTacticsNote.of(lang), style: T.callout.copyWith(color: C.ink))),
              ],
            ),
          )
        else
          for (final (i, e) in entries.indexed) ...[
            if (i > 0) const SizedBox(height: Sp.xl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
              child: _TacticBlock(scamCase: scamCase, tactic: e.key, clueIds: e.value),
            ),
          ],
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, 0),
          child: Text(tacticsCaution.of(lang), style: T.footnote),
        ),
      ],
    );
  }
}

class _TacticBlock extends StatelessWidget {
  const _TacticBlock({required this.scamCase, required this.tactic, required this.clueIds});
  final ScamCase scamCase;
  final Tactic tactic;
  final List<String> clueIds;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    final seen = [for (final id in clueIds) scamCase.clue(id).label.of(lang)].join(' · ');
    Widget part(String heading, String body) => Padding(
          padding: const EdgeInsets.only(top: Sp.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(heading, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(body, style: T.callout.copyWith(fontSize: 15)),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(tactic.icon, size: 22, color: C.ink),
            const SizedBox(width: Sp.m),
            Expanded(child: Semantics(header: true, child: Text(tactic.name.of(lang), style: T.headline))),
          ],
        ),
        part(s.tacticAppeared, seen),
        part(s.tacticWhy, tactic.why.of(lang)),
        part(s.tacticSpot, tactic.spot.of(lang)),
      ],
    );
  }
}
