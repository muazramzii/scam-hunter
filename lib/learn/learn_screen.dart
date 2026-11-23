import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'anatomy_screen.dart';
import 'journal_screen.dart';
import 'kit_screen.dart';
import 'mastery_screen.dart';
import 'quick_scan_screen.dart';

/// The Learn tab: practice, the player's own record, and offline guides.
/// Everything here reuses the case data and never changes scoring or progress.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final solvedCases = [
      for (final c in allCases)
        if (app.progressFor(c).completed) c,
    ];
    final solved = solvedCases.length;
    final stats = app.quickScan;
    final challenge = app.challenge;
    final canChallenge = challengeUnlocked(solvedCases);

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
          // TILIK introduces the page, small enough not to push the first card away.
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const TilikView(expression: TilikExpression.happy, height: 72),
                const SizedBox(width: Sp.s),
                Expanded(child: SpeechBubble(speaker: s.tilikName, text: s.learnIntro)),
              ],
            ),
          ),

          // Quick Scan is the featured object on this page.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
            child: InkPanel(
              color: C.sky,
              shadow: true,
              padding: const EdgeInsets.all(Sp.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text(s.quickScanTitle, style: T.title1)),
                  const SizedBox(height: Sp.xs),
                  Text(s.quickScanSub, style: T.callout.copyWith(color: C.ink)),
                  if (stats.sessions > 0) ...[
                    const SizedBox(height: Sp.m),
                    Text(
                      '${s.quickScanStreak(stats.bestStreak)} · ${s.quickScanSessions(stats.sessions)}',
                      style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700, fontFeatures: T.tabular),
                    ),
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
          const SizedBox(height: Sp.l),

          // Detective Challenge: its own mode, with a saved score and streak.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
            child: InkPanel(
              color: C.accentSoft,
              padding: const EdgeInsets.all(Sp.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_outlined, size: 24, color: C.ink),
                      const SizedBox(width: Sp.s),
                      Expanded(child: Semantics(header: true, child: Text(s.challengeTitle, style: T.title2))),
                    ],
                  ),
                  const SizedBox(height: Sp.xs),
                  Text(s.challengeSub, style: T.callout.copyWith(color: C.ink)),
                  if (challenge.runs > 0) ...[
                    const SizedBox(height: Sp.m),
                    Text(
                      '${s.challengeBest(challenge.bestPercent)} · ${s.challengeStreak(challenge.bestStreak)}',
                      style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                    ),
                  ],
                  const SizedBox(height: Sp.l),
                  if (!canChallenge)
                    Text(s.challengeLocked, style: T.callout.copyWith(color: C.ink, fontWeight: FontWeight.w600))
                  else
                    SecondaryButton(
                      label: s.challengeStart,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => open(const QuickScanScreen(mode: ScanMode.challenge)),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: Sp.l),
          GroupedSection(
            dividerIndent: Sp.l + 28 + Sp.m,
            children: [
              GroupedRow(
                leading: const Icon(Icons.menu_book_outlined, color: C.ink, size: 24),
                title: s.journalTitle,
                subtitle: s.journalCount(solved),
                onTap: () => open(const JournalScreen()),
              ),
              GroupedRow(
                leading: const Icon(Icons.insights_outlined, color: C.ink, size: 24),
                title: s.masteryTitle,
                subtitle: s.masterySub,
                onTap: () => open(const MasteryScreen()),
              ),
              GroupedRow(
                leading: const Icon(Icons.psychology_outlined, color: C.ink, size: 24),
                title: s.anatomyTitle,
                subtitle: s.anatomySub,
                onTap: () => open(const AnatomyScreen()),
              ),
              GroupedRow(
                leading: const Icon(Icons.health_and_safety_outlined, color: C.ink, size: 24),
                title: s.kitTitle,
                subtitle: s.kitSub,
                onTap: () => open(const KitScreen()),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, 0),
            child: Text(s.quickScanNoXp, style: T.footnote),
          ),
        ],
      ),
    );
  }
}
