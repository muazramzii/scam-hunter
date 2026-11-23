import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'mascot_controller.dart';
import 'tilik_expression.dart';
import 'tilik_view.dart';

/// "TILIK says": a small portrait with a speech bubble, shown below the
/// evidence so it can never cover anything the player needs to read.
///
/// It collapses to the portrait alone. When the player has switched the
/// companion off in Settings it takes no space at all.
class TilikCompanion extends StatelessWidget {
  const TilikCompanion({super.key, required this.controller, required this.collapsed, required this.onToggle});

  final MascotController controller;
  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (!app.companion) return const SizedBox.shrink();
    final s = context.s;
    final lang = app.lang;
    final reduce = reducedMotion(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final reaction = controller.reaction;
        final text = reaction?.line.of(lang) ?? '';
        final expression = controller.expression;
        return Padding(
          padding: EdgeInsets.fromLTRB(Sp.gutter, collapsed ? Sp.xs : Sp.s, Sp.gutter, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // The portrait keeps its place; only the pose changes.
              AnimatedSwitcher(
                duration: reduce ? Duration.zero : Motion.fast,
                child: KeyedSubtree(
                  key: ValueKey<TilikExpression>(expression),
                  child: TilikView(expression: expression, height: collapsed ? 32 : 56),
                ),
              ),
              const SizedBox(width: Sp.s),
              Expanded(
                child:
                    collapsed || reaction == null
                        ? const SizedBox(height: 0)
                        : AnimatedSwitcher(
                          duration: reduce ? Duration.zero : Motion.fast,
                          switchInCurve: Motion.decelerate,
                          transitionBuilder:
                              (child, anim) => FadeTransition(
                                opacity: anim,
                                child: ScaleTransition(
                                  scale: Tween(begin: 0.96, end: 1.0).animate(anim),
                                  alignment: Alignment.centerLeft,
                                  child: child,
                                ),
                              ),
                          child: Semantics(
                            liveRegion: true,
                            key: ValueKey<int>(controller.stamp),
                            label: '${s.tilikSays}: $text',
                            child: ExcludeSemantics(child: SpeechBubble(speaker: s.tilikSays, text: text, maxLines: 3)),
                          ),
                        ),
              ),
              IconButton(
                tooltip: collapsed ? s.tilikShow : s.tilikHide,
                visualDensity: VisualDensity.compact,
                onPressed: onToggle,
                icon: Icon(collapsed ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: C.ink),
              ),
            ],
          ),
        );
      },
    );
  }
}
