import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../mascot/tilik_view.dart';
import '../models/case_model.dart';
import '../screens/investigation_screen.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/labels.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'case_stories.dart';
import 'panel_art.dart';
import 'story_scene.dart';

/// A short comic introduction before a case: chapter and title, then two or
/// three panels. The player moves on at their own pace and can skip at any
/// time; the case itself is unchanged by whether the story was watched.
class StoryIntroScreen extends StatefulWidget {
  const StoryIntroScreen({super.key, required this.scamCase, this.replay = false});

  final ScamCase scamCase;

  /// Opened from "Watch the story again": finishing returns to the briefing
  /// instead of starting the investigation.
  final bool replay;

  @override
  State<StoryIntroScreen> createState() => _StoryIntroScreenState();
}

class _StoryIntroScreenState extends State<StoryIntroScreen> {
  int _index = 0;
  late final List<StoryScene> _scenes = storyFor(widget.scamCase.id);

  bool get _last => _index >= _scenes.length - 1;

  void _next() {
    if (_last) {
      _finish();
      return;
    }
    Fx.tap(context);
    setState(() => _index++);
  }

  void _finish() {
    final app = context.appRead;
    app.markStorySeen(widget.scamCase);
    if (widget.replay) {
      Navigator.of(context).pop();
      return;
    }
    Fx.confirm(context);
    Navigator.of(context).pushReplacement(appRoute(context, InvestigationScreen(scamCase: widget.scamCase)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final lang = app.lang;
    final c = widget.scamCase;
    final reduce = reducedMotion(context);
    if (_scenes.isEmpty) {
      // No story for this case: go straight on.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _finish();
      });
      return const Scaffold();
    }
    final scene = _scenes[_index];
    final chapter = chapterFor(c);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.caseNumber(caseNo(c.number))),
        actions: [
          if (scene.skippable)
            TextButton(
              onPressed: _finish,
              child: Text(s.storySkip, style: T.button.copyWith(fontSize: 15, color: C.ink)),
            ),
          const SizedBox(width: Sp.s),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.gutter, 0, Sp.gutter, Sp.xl),
        children: [
          // Title reveal: chapter, then the case.
          Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    s.chapterHeading(chapter.number, chapter.title.of(lang)),
                    style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: Sp.xs),
                Text(c.title.of(lang), style: T.title1),
              ],
            ),
          ),
          const SizedBox(height: Sp.l),
          Semantics(
            label: s.storyPanel(_index + 1, _scenes.length),
            excludeSemantics: true,
            child: SegmentedProgress(total: _scenes.length, filled: _index + 1),
          ),
          const SizedBox(height: Sp.l),
          AnimatedSwitcher(
            duration: reduce ? Duration.zero : Motion.medium,
            switchInCurve: Motion.decelerate,
            switchOutCurve: Curves.easeIn,
            transitionBuilder:
                (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0.05, 0), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
            child: KeyedSubtree(
              key: ValueKey(scene.id),
              child: _Panel(scene: scene, index: _index, total: _scenes.length),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActions(
        showDivider: true,
        children: [
          PrimaryButton(
            label: _last ? (widget.replay ? s.storyDone : s.startInvestigation) : s.storyNext,
            icon: _last ? null : Icons.arrow_forward_rounded,
            onPressed: _next,
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.scene, required this.index, required this.total});
  final StoryScene scene;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.app.lang;
    return Semantics(
      container: true,
      label: '${s.storyPanel(index + 1, total)}. ${scene.semanticText(lang, s.tilikName)}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // On a short phone the picture shrinks so TILIK's line stays in view.
            PanelArtView(scene.art, height: MediaQuery.sizeOf(context).height < 700 ? 124 : 176),
            const SizedBox(height: Sp.m),
            // The caption box: narration, the way a comic narrates.
            Container(
              padding: const EdgeInsets.all(Sp.l),
              decoration: BoxDecoration(
                color: C.accent,
                borderRadius: BorderRadius.circular(R.m),
                border: Border.all(color: C.ink, width: Stroke.line),
              ),
              child: Text(scene.narration.of(lang), style: T.body.copyWith(fontWeight: FontWeight.w600, color: C.ink)),
            ),
            if (scene.dialogue != null) ...[
              const SizedBox(height: Sp.l),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TilikView(expression: scene.mascot, height: 96, animateIn: true),
                  const SizedBox(width: Sp.s),
                  Expanded(child: SpeechBubble(speaker: s.tilikName, text: scene.dialogue!.of(lang), fill: C.surface)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
