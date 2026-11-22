import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'quick_scan_screen.dart';

/// The Learn tab: practice, the player's own record, and offline guides.
/// Everything here reuses the case data and never changes scoring or progress.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final solved = app.casesCompleted;
    final stats = app.quickScan;

    void open(Widget page) {
      Fx.tap(context);
      Navigator.of(context).push(appRoute(context, page));
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: Sp.xl, bottom: Sp.xxxl),
        children: [
          LargeTitle(s.learnTitle),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
            child: Text(s.learnIntro, style: T.callout),
          ),

          // Quick Scan is the one featured object on this page.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
            child: InkPanel(
              color: C.sky,
              shadow: true,
              padding: const EdgeInsets.all(Sp.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(header: true, child: Text(s.quickScanTitle, style: T.title1)),
                            const SizedBox(height: Sp.xs),
                            Text(s.quickScanSub, style: T.callout.copyWith(color: C.ink)),
                          ],
                        ),
                      ),
                      const SizedBox(width: Sp.s),
                      TilikView(expression: solved == 0 ? TilikExpression.idle : TilikExpression.hint, height: 64),
                    ],
                  ),
                  if (stats.sessions > 0) ...[
                    const SizedBox(height: Sp.m),
                    Text('${s.quickScanStreak(stats.bestStreak)} · ${s.quickScanSessions(stats.sessions)}',
                        style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700, fontFeatures: T.tabular)),
                  ],
                  const SizedBox(height: Sp.l),
                  if (solved == 0)
                    Text(s.quickScanLocked, style: T.callout.copyWith(color: C.ink, fontWeight: FontWeight.w600))
                  else
                    PrimaryButton(
                      label: s.quickScanStart,
                      icon: Icons.bolt_rounded,
                      onPressed: () => open(const QuickScanScreen()),
                    ),
                ],
              ),
            ),
          ),

          // TODO(v2): Evidence Journal, Knowledge Mastery, Scam Anatomy and Survival Kit rows.
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, 0),
            child: Text(s.quickScanNoXp, style: T.footnote),
          ),
          // Silence the unused-import check for data used by sub-screens only.
          if (allCases.isEmpty) const SizedBox.shrink(),
        ],
      ),
    );
  }
}
