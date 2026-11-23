import 'package:flutter/material.dart';

import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'survival_kit.dart';

/// Offline guidance for before and after a scam. The first thing on the page is
/// what to do if money has already gone. Contact details can change, so the
/// page shows when it was last checked.
class KitScreen extends StatelessWidget {
  const KitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    return Scaffold(
      appBar: AppBar(title: Text(s.kitTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
            child: InkPanel(
              color: C.accent,
              shadow: true,
              padding: const EdgeInsets.all(Sp.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(header: true, child: Text(kitEmergencyTitle.of(lang), style: T.title1)),
                      ),
                      const TilikView(expression: TilikExpression.encouraging, height: 64),
                    ],
                  ),
                  const SizedBox(height: Sp.m),
                  for (final (i, step) in kitEmergencySteps.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Sp.s),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: C.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: C.ink, width: Stroke.line),
                            ),
                            child: Text('${i + 1}', style: T.title2.copyWith(fontSize: 13)),
                          ),
                          const SizedBox(width: Sp.m),
                          Expanded(
                            child: Text(
                              step.of(lang),
                              style: T.callout.copyWith(color: C.ink, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, 0),
            child: Text(s.kitReviewed(kitLastReviewed), style: T.footnote),
          ),
          SectionHeading(s.kitGuides),
          GroupedSection(
            dividerIndent: Sp.l + 28 + Sp.m,
            children: [
              for (final g in kitGuides)
                GroupedRow(
                  leading: Icon(g.icon, color: C.ink, size: 24),
                  title: g.title.of(lang),
                  subtitle: g.summary.of(lang),
                  onTap: () {
                    Fx.tap(context);
                    Navigator.of(context).push(appRoute(context, KitGuideScreen(guide: g)));
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class KitGuideScreen extends StatelessWidget {
  const KitGuideScreen({super.key, required this.guide});
  final KitGuide guide;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    return Scaffold(
      appBar: AppBar(title: Text(s.kitTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xxl),
        children: [
          LargeTitle(guide.title.of(lang), padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.s)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
            child: Text(guide.summary.of(lang), style: T.body.copyWith(fontWeight: FontWeight.w600)),
          ),
          SectionHeading(s.kitSteps),
          for (final (i, step) in guide.steps.indexed)
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: C.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: C.ink, width: Stroke.line),
                    ),
                    child: Text('${i + 1}', style: T.title2.copyWith(fontSize: 14)),
                  ),
                  const SizedBox(width: Sp.m),
                  Expanded(child: Text(step.of(lang), style: T.callout.copyWith(color: C.ink))),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, 0),
            child: Text(s.kitReviewed(kitLastReviewed), style: T.footnote),
          ),
        ],
      ),
    );
  }
}
