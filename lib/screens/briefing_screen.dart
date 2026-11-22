import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/lang.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/motion.dart';
import '../ui/tokens.dart';
import '../story/case_stories.dart';
import '../story/story_screen.dart';
import 'investigation_screen.dart';

class BriefingScreen extends StatelessWidget {
  const BriefingScreen({super.key, required this.scamCase});

  final ScamCase scamCase;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final lang = app.lang;
    final steps = [s.howTo1, s.howTo2, s.howTo3];

    return Scaffold(
      appBar: AppBar(title: Text(s.caseNumber(caseNo(scamCase.number)))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.xl),
        // The file opens in reading order: title first, then each section.
        children: [
          for (final (i, w) in _sections(context, s, lang, steps).indexed)
            Reveal(delay: Reveal.stagger(i, stepMs: 50, maxMs: 300), child: w),
        ],
      ),
      bottomNavigationBar: BottomActions(
        showDivider: true,
        children: [
          PrimaryButton(
            label: s.startInvestigation,
            onPressed: () {
              Fx.tap(context);
              // A first visit gets the short comic story; it can be skipped,
              // and is switched off for good in Settings.
              final showStory = app.storyIntros && !app.hasSeenStory(scamCase) && storyFor(scamCase.id).isNotEmpty;
              final next = showStory ? StoryIntroScreen(scamCase: scamCase) : InvestigationScreen(scamCase: scamCase);
              Navigator.of(context).pushReplacement(appRoute(context, next));
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(BuildContext context, AppLocalizations s, Lang lang, List<String> steps) {
    return [
          LargeTitle(scamCase.title.of(lang), padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.s, Sp.gutter, Sp.m)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
            child: Row(
              children: [
                Icon(scamCase.category.icon, size: 16, color: C.ink),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(scamCase.category.label.of(lang), style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: Sp.l),
                DifficultyMeter(difficulty: scamCase.difficulty, label: difficultyLabel(s, scamCase.difficulty)),
              ],
            ),
          ),
          SectionHeading(s.background),
          _Prose(scamCase.background.of(lang)),
          SectionHeading(s.objective),
          // The instruction the player carries into the case: the page's one panel.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
            child: InkPanel(
              color: C.sky,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.search_rounded, color: C.ink, size: 24),
                  const SizedBox(width: Sp.m),
                  Expanded(
                    child: Text(scamCase.objective.of(lang), style: T.body.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
          if (storyFor(scamCase.id).isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter - 8, Sp.s, Sp.gutter, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    Fx.tap(context);
                    Navigator.of(context).push(appRoute(context, StoryIntroScreen(scamCase: scamCase, replay: true)));
                  },
                  icon: const Icon(Icons.auto_stories_outlined, size: 20, color: C.ink),
                  label: Text(s.storyReplay, style: T.subhead.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          SectionHeading(s.howToPlay),
          for (final (i, step) in steps.indexed)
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
                  Expanded(child: Text(step, style: T.callout.copyWith(color: C.ink))),
                ],
              ),
            ),
    ];
  }
}

class _Prose extends StatelessWidget {
  const _Prose(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
      child: Text(text, style: T.body),
    );
  }
}
