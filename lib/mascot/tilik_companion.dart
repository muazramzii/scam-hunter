import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'mascot_controller.dart';
import 'mascot_reactions.dart';
import 'tilik_animated.dart';
import 'tilik_expression.dart';
import 'tilik_view.dart';

/// How long a reaction is shown before TILIK settles back to idle. What TILIK
/// said stays in the bubble.
const reactionHold = Duration(milliseconds: 2600);

/// When the thinking chime sounds: as the magnifier comes up.
const thinkingChimeAt = Duration(milliseconds: 440);

/// "TILIK says": TILIK as a whole figure with a speech bubble, shown below the
/// evidence so he can never cover anything the player needs to read.
///
/// At rest he breathes (the idle pictures). When the player opens new evidence
/// he looks it over with them: one pass of the thinking pictures, then idle. Any
/// other reaction shows its drawn pose for [reactionHold], then idle.
///
/// The newest reaction replaces the one on show, except that thinking waits its
/// turn: it never cuts another reaction short. Each reaction is acted out once,
/// even if this widget is built anew.
///
/// He collapses to a small portrait. When the player has switched the companion
/// off in Settings he takes no space, does nothing and makes no sound.
class TilikCompanion extends StatefulWidget {
  const TilikCompanion({
    super.key,
    required this.controller,
    required this.collapsed,
    required this.onToggle,
    this.onSettled,
  });

  final MascotController controller;
  final bool collapsed;
  final VoidCallback onToggle;

  /// Called when a reaction has had its full time and nothing is waiting.
  final VoidCallback? onSettled;

  /// Large enough to read his face and the magnifier, smaller on short screens
  /// so the evidence keeps its room.
  static double heightFor(Size screen) => (screen.height * 0.11).clamp(72.0, 104.0);

  /// As tall as the button beside it, so collapsing costs no extra space.
  static const collapsedHeight = 48.0;

  @override
  State<TilikCompanion> createState() => _TilikCompanionState();
}

class _TilikCompanionState extends State<TilikCompanion> with SingleTickerProviderStateMixin, PageArrival {
  // Also the clock for how long a line can be read, so the system's "remove
  // animations" setting must not cut it short.
  late final AnimationController _hold;

  /// The reaction in the bubble, and its stamp.
  MascotReaction? _said;
  int _saidStamp = 0;

  /// Whether TILIK is in the pose of [_said]; otherwise he is at rest.
  bool _acting = false;

  /// Thinking that waits for the reaction on show to finish.
  bool _waiting = false;
  bool _arrived = false;
  bool _chimed = false;

  @override
  void initState() {
    super.initState();
    _hold =
        AnimationController(vsync: this, duration: reactionHold, animationBehavior: AnimationBehavior.preserve)
          ..addListener(_onTick)
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed) _onHeld();
          });
    widget.controller.addListener(_onReaction);
    _say();
  }

  void _say() {
    _said = widget.controller.reaction;
    _saidStamp = widget.controller.stamp;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.app.companion) return;
    // Ready before they are needed, so TILIK never blinks out between states.
    final height = TilikCompanion.heightFor(MediaQuery.sizeOf(context));
    precacheTilik(context, TilikAnimationState.idle, height);
    precacheTilik(context, TilikAnimationState.thinking, height);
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

  @override
  void onPageArrived() {
    _arrived = true;
    if (widget.controller.stamp != widget.controller.shownStamp) _show();
  }

  void _onReaction() {
    final reaction = widget.controller.reaction;
    if (!_arrived) {
      setState(_say);
    } else if (_acting && !_said!.isThinking && (reaction?.isThinking ?? false)) {
      _waiting = true;
    } else {
      _show();
    }
  }

  void _show() {
    final c = widget.controller;
    c.shownStamp = c.stamp;
    _waiting = false;
    _chimed = false;
    final reaction = c.reaction;
    final acts = reaction != null && reaction.expression != TilikExpression.idle && context.appRead.companion;
    acts ? _hold.forward(from: 0) : _hold.stop();
    setState(() {
      _say();
      _acting = acts;
    });
  }

  void _onTick() {
    if (_chimed || !_acting || !_said!.isThinking) return;
    final t = _hold.duration! * _hold.value;
    if (t < thinkingChimeAt) return;
    _chimed = true;
    // After the app was in the background the clock jumps ahead; a late chime
    // would belong to nothing on screen.
    if (t < thinkingChimeAt * 2) Fx.think(context);
  }

  /// The thinking pictures have played. His line stays for the rest of the hold.
  void _onThought(int stamp) {
    if (mounted && stamp == _saidStamp) setState(() => _acting = false);
  }

  void _onHeld() {
    if (_waiting) {
      _show();
      return;
    }
    setState(() => _acting = false);
    widget.onSettled?.call();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (!app.companion) return const SizedBox.shrink();
    final s = context.s;
    final reduce = reducedMotion(context);
    final collapsed = widget.collapsed;
    final said = _said;
    final text = said?.line.of(app.lang) ?? '';
    final pose = _acting ? said!.expression : TilikExpression.idle;
    final stamp = _saidStamp;
    final full = TilikCompanion.heightFor(MediaQuery.sizeOf(context));
    final height = collapsed ? TilikCompanion.collapsedHeight : full;

    return Padding(
      // The pictures have some empty space on the left; the evidence starts at the gutter.
      padding: EdgeInsets.fromLTRB(Sp.gutter - Sp.s, collapsed ? Sp.xs : Sp.s, Sp.gutter - Sp.s, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // TILIK keeps his place and size; only the pose changes.
          SizedBox(
            width: tilikFigureWidth(height, TilikAnimationState.thinking),
            height: height,
            child: AnimatedSwitcher(
              duration: reduce ? Duration.zero : Motion.fast,
              // The new picture covers the old one before the old one goes, so
              // he never turns see-through between two poses.
              switchInCurve: const Interval(0, 0.5),
              switchOutCurve: const Interval(0, 0.5),
              child: KeyedSubtree(
                // Thinking about something new starts from its first picture.
                key: ValueKey((pose, pose == TilikExpression.thinking ? stamp : 0)),
                // The pictures are always built at full size and scaled to fit, so
                // collapsing neither decodes them again nor starts them over.
                child: FittedBox(
                  child: switch (pose) {
                    TilikExpression.idle => TilikAnimated(height: full),
                    TilikExpression.thinking => TilikAnimated(
                      state: TilikAnimationState.thinking,
                      height: full,
                      onFinished: () => _onThought(stamp),
                    ),
                    _ => TilikView(expression: pose, height: full, bust: collapsed),
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: Sp.s),
          Expanded(
            child:
                collapsed || said == null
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
                        key: ValueKey(_saidStamp),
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
