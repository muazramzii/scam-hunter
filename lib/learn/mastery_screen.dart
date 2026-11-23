import 'package:flutter/material.dart';

import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'mastery.dart';

/// How well the player does on each kind of scam. Every figure is plain
/// arithmetic on their own results, and the screen says how it is worked out.
class MasteryScreen extends StatelessWidget {
  const MasteryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final lang = app.lang;
    final rows = masteryRows(app.progressFor);
    return Scaffold(
      appBar: AppBar(title: Text(s.masteryTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const TilikView(expression: TilikExpression.thinking, height: 84),
                const SizedBox(width: Sp.s),
                Expanded(child: SpeechBubble(speaker: s.tilikName, text: s.masteryFootnote)),
              ],
            ),
          ),
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Hairline(indent: Sp.gutter),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, Sp.l),
              child: Semantics(
                container: true,
                label:
                    '${r.group.name.of(lang)}. ${r.level.label.of(lang)}. ${s.masteryDetail(r.average, r.solved, r.cases.length)}',
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(r.group.icon, size: 22, color: C.ink),
                          const SizedBox(width: Sp.m),
                          Expanded(child: Text(r.group.name.of(lang), style: T.headline)),
                          Text(
                            r.level.label.of(lang),
                            style: T.subhead.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: Sp.m),
                      ProgressLine(value: r.average / 100),
                      const SizedBox(height: Sp.s),
                      Text(
                        s.masteryDetail(r.average, r.solved, r.cases.length),
                        style: T.footnote.copyWith(fontFeatures: T.tabular),
                      ),
                      if (r.accuracy != null)
                        Text(s.masteryAccuracy(r.accuracy!), style: T.footnote.copyWith(fontFeatures: T.tabular)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
