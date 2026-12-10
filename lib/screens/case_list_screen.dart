import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../mascot/tilik_animated.dart';
import '../mascot/tilik_expression.dart';
import '../mascot/tilik_view.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/tokens.dart';
import 'briefing_screen.dart';

enum _Filter { all, open, solved }

class CaseListScreen extends StatefulWidget {
  const CaseListScreen({super.key});

  @override
  State<CaseListScreen> createState() => _CaseListScreenState();
}

class _CaseListScreenState extends State<CaseListScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    bool shown(ScamCase c) {
      final done = app.progressFor(c).completed;
      return switch (_filter) {
        _Filter.all => true,
        _Filter.open => !done,
        _Filter.solved => done,
      };
    }

    final groups =
        [for (final ch in chapters) (ch, casesIn(ch).where(shown).toList())].where((g) => g.$2.isNotEmpty).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: Sp.xl, bottom: Sp.xxl),
        children: [
          // TILIK keeps the player company, small and beside the title, so the
          // case list stays the focus.
          LargeTitle(s.casesTitle, trailing: const TilikAnimated(height: 56)),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.l),
            child: SegmentedControl<_Filter>(
              options: [(_Filter.all, s.filterAll), (_Filter.open, s.filterOpen), (_Filter.solved, s.filterSolved)],
              value: _filter,
              onChanged: (f) {
                Fx.tap(context);
                setState(() => _filter = f);
              },
            ),
          ),
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.gutter, vertical: Sp.xxl),
              child: Text(s.emptyFilter, style: T.callout, textAlign: TextAlign.center),
            ),
          for (final (gi, (ch, cases)) in groups.indexed) ...[
            _ChapterHeading(chapter: ch, first: gi == 0),
            for (final (i, c) in cases.indexed) ...[
              if (i > 0) const Hairline(indent: Sp.gutter + 60),
              _CaseRow(scamCase: c),
            ],
          ],
          if (_filter == _Filter.all) ...[
            SectionHeading(s.chapterSoon(chapters.length + 1)),
            for (final (i, u) in upcomingCases.indexed) ...[
              if (i > 0) const Hairline(indent: Sp.gutter + 52),
              _UpcomingRow(upcoming: u),
            ],
          ],
        ],
      ),
    );
  }
}

/// Chapter title with how many of its cases are solved, and a one-line
/// summary of what the chapter is about.
class _ChapterHeading extends StatelessWidget {
  const _ChapterHeading({required this.chapter, required this.first});
  final Chapter chapter;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final cases = casesIn(chapter);
    final done = cases.where((c) => app.progressFor(c).completed).length;
    final complete = done == cases.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(Sp.gutter, first ? Sp.s : Sp.xxl, Sp.gutter, Sp.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(s.chapterHeading(chapter.number, chapter.title.of(app.lang)), style: T.title2),
                ),
              ),
              Semantics(
                label: s.chapterProgressLabel(done, cases.length),
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (complete) ...[
                      // A finished chapter: TILIK is proud, and the check is there for everyone.
                      const TilikView(expression: TilikExpression.proud, height: 32),
                      const SizedBox(width: 4),
                      const Icon(Icons.check_circle_rounded, size: 16, color: C.success),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      s.chapterProgress(done, cases.length),
                      style: T.subhead.copyWith(color: C.ink, fontWeight: FontWeight.w700, fontFeatures: T.tabular),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.xs),
          Text(chapter.summary.of(app.lang), style: T.footnote),
        ],
      ),
    );
  }
}

class _CaseRow extends StatelessWidget {
  const _CaseRow({required this.scamCase});
  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final unlocked = app.isUnlocked(scamCase);
    final progress = app.progressFor(scamCase);
    final lang = app.lang;

    Widget status;
    if (!unlocked) {
      status = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline_rounded, size: 14, color: C.inkSecondary),
          const SizedBox(width: 4),
          Flexible(child: Text(s.lockedHint(caseNo(scamCase.number - 1)), style: T.footnote)),
        ],
      );
    } else if (progress.completed) {
      status = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, size: 14, color: C.success),
          const SizedBox(width: 4),
          Text(s.bestScore(progress.bestScore), style: T.footnote.copyWith(fontFeatures: T.tabular)),
        ],
      );
    } else {
      status = Text(s.notPlayed, style: T.footnote);
    }

    return Semantics(
      button: true,
      enabled: unlocked,
      child: InkWell(
        onTap: () {
          if (!unlocked) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(s.lockedHint(caseNo(scamCase.number - 1)))));
            return;
          }
          Fx.tap(context);
          Navigator.of(context).push(appRoute(context, BriefingScreen(scamCase: scamCase)));
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.l, Sp.gutter, Sp.l),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The number tile's fill is the case's state: yellow = play next,
              // white = solved, newsprint = locked.
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !unlocked ? C.sunken : (progress.completed ? C.surface : C.accent),
                  borderRadius: BorderRadius.circular(R.m),
                  border: Border.all(color: unlocked ? C.ink : C.inkTertiary, width: Stroke.line),
                ),
                child: Text(
                  caseNo(scamCase.number),
                  style: T.stat.copyWith(fontSize: 22, color: unlocked ? C.ink : C.inkSecondary),
                ),
              ),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scamCase.title.of(lang),
                      style: T.title2.copyWith(fontSize: 18, color: unlocked ? C.ink : C.inkSecondary),
                    ),
                    const SizedBox(height: 3),
                    Text(scamCase.summary.of(lang), style: T.callout.copyWith(fontSize: 15)),
                    const SizedBox(height: Sp.s),
                    Row(
                      children: [
                        Icon(scamCase.category.icon, size: 15, color: C.inkSecondary),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            scamCase.category.label.of(lang),
                            style: T.footnote,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: Sp.m),
                        DifficultyMeter(
                          difficulty: scamCase.difficulty,
                          label: difficultyLabel(s, scamCase.difficulty),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    status,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.upcoming});
  final UpcomingCase upcoming;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.gutter, vertical: Sp.m),
      child: Row(
        children: [
          SizedBox(width: 40, child: Icon(upcoming.category.icon, color: C.inkTertiary, size: 22)),
          const SizedBox(width: Sp.m),
          Expanded(
            child: Text(upcoming.category.label.of(context.app.lang), style: T.body.copyWith(color: C.inkSecondary)),
          ),
        ],
      ),
    );
  }
}
