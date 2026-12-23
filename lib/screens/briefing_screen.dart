import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/lang.dart';
import '../mascot/tilik_animated.dart';
import '../mascot/tilik_companion.dart';
import '../models/case_model.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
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
              child: Text(
                scamCase.category.label.of(lang),
                style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
              ),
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
      if (context.app.companion)
        _ObjectiveFromTilik(scamCase.objective.of(lang))
      else
        _ObjectivePanel(scamCase.objective.of(lang)),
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
    return Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.gutter), child: Text(text, style: T.body));
  }
}

/// The objective as TILIK puts it to the player: he thinks it over once when the
/// page has arrived, then rests.
class _ObjectiveFromTilik extends StatefulWidget {
  const _ObjectiveFromTilik(this.text);
  final String text;

  @override
  State<_ObjectiveFromTilik> createState() => _ObjectiveFromTilikState();
}

class _ObjectiveFromTilikState extends State<_ObjectiveFromTilik> with PageArrival, AutomaticKeepAliveClientMixin {
  bool _thinking = false;

  /// Scrolling away and back must not make him think again.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheTilik(context, TilikAnimationState.thinking, TilikCompanion.heightFor(MediaQuery.sizeOf(context)));
  }

  @override
  void onPageArrived() => setState(() => _thinking = true);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final height = TilikCompanion.heightFor(MediaQuery.sizeOf(context));
    // With reduced motion there is nothing to return from, so the picture stays.
    final thinking = _thinking || reducedMotion(context);
    return Padding(
      // The pictures have some empty space on the left, so this lines TILIK up with the text.
      padding: const EdgeInsets.fromLTRB(Sp.gutter - Sp.m, 0, Sp.gutter, 0),
      child: Row(
        children: [
          SizedBox(
            width: tilikFigureWidth(height, TilikAnimationState.thinking),
            height: height,
            child: Center(
              child: TilikAnimated(
                state: thinking ? TilikAnimationState.thinking : TilikAnimationState.idle,
                height: height,
                onFinished: () => setState(() => _thinking = false),
              ),
            ),
          ),
          const SizedBox(width: Sp.s),
          Expanded(
            child: SpeechBubble(
              speaker: context.s.tilikName,
              text: widget.text,
              fill: C.sky,
              style: T.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// The objective when the player has switched TILIK off.
class _ObjectivePanel extends StatelessWidget {
  const _ObjectivePanel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
      child: InkPanel(
        color: C.sky,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.search_rounded, color: C.ink, size: 24),
            const SizedBox(width: Sp.m),
            Expanded(child: Text(text, style: T.body.copyWith(fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}
