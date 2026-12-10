import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../l10n/gen/app_localizations.dart';
import '../logic/progression.dart';
import '../mascot/celebration_events.dart';
import '../mascot/celebration_widgets.dart';
import '../mascot/tilik_animated.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/motion.dart';
import '../ui/tokens.dart';
import 'briefing_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenCases});

  final VoidCallback onOpenCases;

  static String greeting(AppLocalizations s, String name, DateTime now) {
    final h = now.hour;
    if (h < 12) return s.greetingMorning(name);
    if (h < 14) return s.greetingNoon(name);
    if (h < 19) return s.greetingAfternoon(name);
    return s.greetingEvening(name);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final next = app.nextCase;
    final name = app.name.isEmpty ? s.defaultName : app.name;
    final review = app.casesToReview;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: Sp.xl, bottom: Sp.xxl),
        children: [
          LargeTitle(
            greeting(s, name, DateTime.now()),
            padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.l),
          ),
          const _LevelBlock(),
          const SizedBox(height: Sp.xl),
          Reveal(
            delay: const Duration(milliseconds: 80),
            offset: const Offset(0, 24),
            duration: const Duration(milliseconds: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
              // Keyed by case so a newly unlocked case rises in again.
              child:
                  next == null
                      ? _AllSolved(onOpenCases: onOpenCases)
                      : KeyedSubtree(key: ValueKey(next.id), child: _NextCaseCover(scamCase: next)),
            ),
          ),
          const _DailyChallenge(),
          const SizedBox(height: Sp.xxl),
          const _Stats(),
          if (review.isNotEmpty) ...[
            SectionHeading(s.reviewHeading),
            for (final (i, c) in review.indexed) ...[
              if (i > 0) const Hairline(indent: Sp.gutter + 48),
              Reveal(
                key: ValueKey('review-${c.id}'),
                delay: Duration(milliseconds: 240 + i * 70),
                child: _ReviewRow(scamCase: c),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LevelBlock extends StatelessWidget {
  const _LevelBlock();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final level = app.level;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.levelLine(level, levelTitle(level).of(app.lang)), style: T.subhead)),
              const CoinMark(size: 14),
              const SizedBox(width: 5),
              // Rolls to the new total when coins are earned or spent.
              CountUp(value: app.coins, style: T.footnote, format: s.coinsCount),
            ],
          ),
          const SizedBox(height: Sp.m),
          ProgressLine(value: levelProgress(app.xp)),
          const SizedBox(height: Sp.s),
          CountUp(value: xpToNextLevel(app.xp), style: T.footnote, format: s.xpToNext),
        ],
      ),
    );
  }
}

/// The next unsolved case, presented as the page's one featured object.
class _NextCaseCover extends StatelessWidget {
  const _NextCaseCover({required this.scamCase});
  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final chapter = chapterFor(scamCase);
    // The screen's one featured panel: a yellow case-file cover with the hard
    // shadow, and the "SCAM?" stamp posing the question the case answers.
    return InkPanel(
      color: C.accent,
      shadow: true,
      padding: const EdgeInsets.fromLTRB(Sp.xl, Sp.l, Sp.l, Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  label: s.caseOf(scamCase.number, allCases.length),
                  excludeSemantics: true,
                  // Scales down rather than overflowing on narrow phones or with larger text.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(caseNo(scamCase.number), style: T.numeral.copyWith(fontSize: 64)),
                        const SizedBox(width: Sp.s),
                        Text('/ ${caseNo(allCases.length)}', style: T.title2.copyWith(fontFeatures: T.tabular)),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(padding: const EdgeInsets.only(top: Sp.s), child: Stamp(s.stampQuestion, size: 18, angle: 0.16)),
            ],
          ),
          Text(
            s.chapterHeading(chapter.number, chapter.title.of(app.lang)),
            style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: Sp.xs),
          Text(scamCase.title.of(app.lang), style: T.title1),
          const SizedBox(height: Sp.s),
          Text(scamCase.summary.of(app.lang), style: T.callout.copyWith(color: C.ink)),
          const SizedBox(height: Sp.l),
          Row(
            children: [
              Icon(scamCase.category.icon, size: 16, color: C.ink),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  scamCase.category.label.of(app.lang),
                  style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: Sp.l),
              DifficultyMeter(difficulty: scamCase.difficulty, label: difficultyLabel(s, scamCase.difficulty)),
            ],
          ),
          const SizedBox(height: Sp.xl),
          PrimaryButton(
            label: s.startInvestigation,
            onYellow: true,
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              Fx.tap(context);
              Navigator.of(context).push(appRoute(context, BriefingScreen(scamCase: scamCase)));
            },
          ),
        ],
      ),
    );
  }
}

class _AllSolved extends StatelessWidget {
  const _AllSolved({required this.onOpenCases});
  final VoidCallback onOpenCases;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return InkPanel(
      color: C.accent,
      shadow: true,
      padding: const EdgeInsets.all(Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_outlined, color: C.ink, size: 30),
          const SizedBox(height: Sp.m),
          Text(s.allSolvedTitle, style: T.title2),
          const SizedBox(height: Sp.s),
          Text(s.allSolvedBody, style: T.callout.copyWith(color: C.ink)),
          const SizedBox(height: Sp.xl),
          PrimaryButton(label: s.browseCases, onYellow: true, onPressed: onOpenCases),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.scamCase});
  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return InkWell(
      onTap: () => Navigator.of(context).push(appRoute(context, BriefingScreen(scamCase: scamCase))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sp.gutter, vertical: Sp.m),
        child: Row(
          children: [
            CategoryGlyph(scamCase.category.icon, size: 36),
            const SizedBox(width: Sp.m),
            Expanded(child: Text(scamCase.title.of(app.lang), style: T.headline)),
            Text(
              context.s.bestScore(app.progressFor(scamCase).bestScore),
              style: T.footnote.copyWith(fontFeatures: T.tabular),
            ),
            const SizedBox(width: Sp.xs),
            const Icon(Icons.chevron_right_rounded, color: C.ink),
          ],
        ),
      ),
    );
  }
}

class _DailyChallenge extends StatelessWidget {
  const _DailyChallenge();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final mission = app.todaysMission;
    final progress = app.missionProgress;
    final claimed = app.missionClaimed;
    if (app.canClaimMission) precacheCelebrationBanner(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(s.dailyChallenge),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
          child: InkPanel(
            color: C.sky,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        mission.description.of(app.lang),
                        style: T.body.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: Sp.s),
                    // TILIK reflects today's mission: ready to claim, done, or breathing
                    // quietly while it is still under way.
                    // It steps out of sight (keeping its space) while the bigger TILIK
                    // below is cheering, so there are never two of them.
                    ListenableBuilder(
                      listenable: app.celebrations,
                      builder:
                          (context, child) => Visibility(
                            visible: !(app.celebrations.active?.onHome ?? false),
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            // Paused while hidden: the cheer below has priority.
                            child: TickerMode(enabled: !(app.celebrations.active?.onHome ?? false), child: child!),
                          ),
                      child: SizedBox(
                        width: tilikFigureWidth(84),
                        height: 84,
                        child: Center(
                          child:
                              claimed || app.canClaimMission
                                  ? TilikView(
                                    expression: claimed ? TilikExpression.proud : TilikExpression.celebrating,
                                    height: 56,
                                  )
                                  : const TilikAnimated(height: 84),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.m),
                Row(
                  children: [
                    Expanded(
                      child: SegmentedProgress(
                        total: mission.target,
                        filled: progress,
                        color: claimed ? C.successFill : C.accent,
                      ),
                    ),
                    const SizedBox(width: Sp.m),
                    Text('$progress/${mission.target}', style: T.subhead.copyWith(fontFeatures: T.tabular)),
                  ],
                ),
                const SizedBox(height: Sp.m),
                AnimatedSwitcher(
                  duration: reducedMotion(context) ? Duration.zero : Motion.medium,
                  switchInCurve: Motion.decelerate,
                  layoutBuilder:
                      (current, previous) =>
                          Stack(alignment: Alignment.centerLeft, children: [...previous, if (current != null) current]),
                  child:
                      app.canClaimMission
                          ? SecondaryButton(
                            key: const ValueKey('claim'),
                            label: s.claimReward,
                            icon: Icons.redeem_outlined,
                            onPressed: () {
                              final levelBefore = app.level;
                              app.claimMission();
                              // One sound and one celebration: a level reached outranks the reward.
                              if (app.level > levelBefore) {
                                Fx.levelUp(context);
                                app.celebrations.enqueue([levelUpEvent(app.level)]);
                              } else {
                                Fx.reward(context);
                              }
                            },
                          )
                          : claimed
                          ? CelebrationBanner(
                            key: const ValueKey('claimed'),
                            child: Row(
                              children: [
                                const AnimatedCheck(size: 18),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    s.rewardClaimed,
                                    style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          )
                          : Text(
                            s.rewardPending,
                            key: const ValueKey('pending'),
                            style: T.footnote.copyWith(color: C.ink),
                          ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    // Each figure rolls up from zero the first time Home appears, then to new
    // values as the player progresses.
    Widget stat(int value, String Function(int) fmt, String label) => Expanded(
      child: Semantics(
        label: '${fmt(value)} $label',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CountUp(value: value, from: 0, style: T.stat, format: fmt, delay: const Duration(milliseconds: 200)),
            const SizedBox(height: 2),
            Text(label, style: T.footnote),
          ],
        ),
      ),
    );
    const divider = SizedBox(height: 44, child: VerticalDivider(width: Sp.xl, thickness: Stroke.line, color: C.ink));
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: Sp.gutter),
          child: Divider(height: Stroke.line, thickness: Stroke.line, color: C.ink),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              stat(app.casesCompleted, (v) => '$v/${allCases.length}', s.statCases),
              divider,
              stat(app.totalRedFlags, (v) => '$v', s.statEvidence),
              divider,
              stat(app.achievements.length, (v) => '$v/${Achievement.values.length}', s.statAchievements),
            ],
          ),
        ),
      ],
    );
  }
}
