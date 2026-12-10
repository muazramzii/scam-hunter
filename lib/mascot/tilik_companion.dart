import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'mascot_controller.dart';
import 'tilik_animated.dart';
import 'tilik_expression.dart';
import 'tilik_view.dart';

/// How long a reaction pose is held before TILIK settles back to idle. What
/// TILIK said stays in the bubble.
const reactionHold = Duration(milliseconds: 2600);

/// "TILIK says": a small portrait with a speech bubble, shown below the
/// evidence so it can never cover anything the player needs to read.
///
/// At rest TILIK breathes (the idle pictures). A reaction shows its drawn pose
/// for [reactionHold], then TILIK returns to idle; a new reaction during the
/// hold replaces it and starts the hold again.
///
/// It collapses to the portrait alone. When the player has switched the
/// companion off in Settings it takes no space at all.
class TilikCompanion extends StatefulWidget {
  const TilikCompanion({super.key, required this.controller, required this.collapsed, required this.onToggle});

  final MascotController controller;
  final bool collapsed;
  final VoidCallback onToggle;

  @override
  State<TilikCompanion> createState() => _TilikCompanionState();
}

class _TilikCompanionState extends State<TilikCompanion> with SingleTickerProviderStateMixin {
  // Also the clock for how long a pose is held, so the system's "remove
  // animations" setting must not cut it short.
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: reactionHold,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((s) {
    if (s == AnimationStatus.completed) setState(() => _holding = false);
  });

  bool _holding = false;
  int _seenStamp = -1;
  bool _mountedOnce = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onReaction);
    _onReaction();
  }

  @override
  void didUpdateWidget(TilikCompanion old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onReaction);
      widget.controller.addListener(_onReaction);
      _onReaction();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onReaction);
    _hold.dispose();
    super.dispose();
  }

  void _onReaction() {
    final c = widget.controller;
    if (c.stamp == _seenStamp) return;
    _seenStamp = c.stamp;
    final special = c.expression != TilikExpression.idle;
    if (special) {
      _hold.forward(from: 0);
    } else {
      _hold.stop();
    }
    // Called once from initState, where there is nothing to rebuild yet.
    if (_mountedOnce) {
      setState(() => _holding = special);
    } else {
      _holding = special;
      _mountedOnce = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (!app.companion) return const SizedBox.shrink();
    final s = context.s;
    final lang = app.lang;
    final reduce = reducedMotion(context);
    final controller = widget.controller;
    final collapsed = widget.collapsed;
    final reaction = controller.reaction;
    final text = reaction?.line.of(lang) ?? '';
    final pose = _holding ? controller.expression : TilikExpression.idle;
    final height = collapsed ? 32.0 : 56.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(Sp.gutter, collapsed ? Sp.xs : Sp.s, Sp.gutter, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // The portrait keeps its place and size; only the pose changes.
          SizedBox(
            width: height * 212 / 206,
            height: height,
            child: AnimatedSwitcher(
              duration: reduce ? Duration.zero : Motion.fast,
              child: KeyedSubtree(
                key: ValueKey<TilikExpression>(pose),
                child: Center(
                  child:
                      pose == TilikExpression.idle
                          ? TilikAnimated(height: height)
                          : TilikView(expression: pose, height: height),
                ),
              ),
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
            onPressed: widget.onToggle,
            icon: Icon(collapsed ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: C.ink),
          ),
        ],
      ),
    );
  }
}
