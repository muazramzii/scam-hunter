import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../state/app_scope.dart';
import '../ui/motion.dart';
import 'tilik_expression.dart';
import 'tilik_view.dart';

/// The states TILIK can be animated in. [idle], [greeting] and [thinking] have
/// their own pictures so far; the others are drawn by the vector [TilikView] until
/// theirs are added to [tilikSprites].
enum TilikAnimationState {
  idle(TilikExpression.idle),
  greeting(TilikExpression.happy, L('TILIK melambai tanda hai', 'TILIK waves hello')),
  celebrating(TilikExpression.celebrating),
  thinking(TilikExpression.thinking),
  surprised(TilikExpression.surprised),
  warning(TilikExpression.warning);

  const TilikAnimationState(this.expression, [this._description]);

  /// The drawn pose used while this state has no pictures, or when they cannot
  /// be loaded.
  final TilikExpression expression;
  final L? _description;

  /// What screen readers hear.
  L get description => _description ?? expression.description;
}

/// The picture sequence for one state: a loop, or a one-shot that stops on its
/// last picture.
class TilikSprite {
  const TilikSprite({
    required this.frames,
    required this.sequence,
    required this.frameDuration,
    required this.still,
    required this.size,
    this.loops = true,
    this.lead = Duration.zero,
  });

  /// Each distinct picture once.
  final List<String> frames;

  /// Indexes into [frames], in playing order.
  final List<int> sequence;

  final Duration frameDuration;

  /// Index into [frames] of the picture shown when motion is reduced.
  final int still;

  /// Pixel size of every frame.
  final Size size;

  /// False for a sequence that plays once and stops.
  final bool loops;

  /// How long the first picture is held before the sequence starts.
  final Duration lead;

  /// One pass, from start to end.
  Duration get duration => lead + frameDuration * sequence.length;

  /// Position in [sequence] at [progress] (0 to 1) of [duration].
  int stepAt(double progress) {
    final t = progress * duration.inMicroseconds - lead.inMicroseconds;
    return (t / frameDuration.inMicroseconds).floor().clamp(0, sequence.length - 1);
  }
}

/// TILIK breathing at rest (see design_source/02_TILIK_Idle).
///
/// The pack has eight frames but only five distinct pictures: it plays
/// 01 02 03 04 05 06 07 08, where 04 is 02, 05 is 01 and 08 is 06, and 01 is
/// the supplied static picture.
const tilikIdleSprite = TilikSprite(
  frames: [
    'assets/tilik/idle/tilik_idle_static.png',
    'assets/tilik/idle/tilik_idle_02.png',
    'assets/tilik/idle/tilik_idle_03.png',
    'assets/tilik/idle/tilik_idle_06.png',
    'assets/tilik/idle/tilik_idle_07.png',
  ],
  sequence: [0, 1, 2, 1, 0, 3, 4, 3],
  frameDuration: Duration(milliseconds: 180),
  still: 0,
  size: Size(461, 576),
);

/// TILIK waving hello, once (see design_source/03_TILIK_Greeting).
///
/// The pack has four pictures: friendly, hand coming up, hand high, hand down.
/// One straight pass raises the hand only once, so the two raised pictures are
/// repeated to make three waves: 01 02 03 02 03 02 03 04, at the pack's own
/// 180 ms each. The short [TilikSprite.lead] lets the page finish arriving.
///
/// The pictures are cropped so that TILIK's feet are in the same place in all
/// four, and in the same place as in [tilikIdleSprite] when both are centred.
const tilikGreetingSprite = TilikSprite(
  frames: [
    'assets/tilik/greeting/tilik_greeting_static.png',
    'assets/tilik/greeting/tilik_greeting_02.png',
    'assets/tilik/greeting/tilik_greeting_03.png',
    'assets/tilik/greeting/tilik_greeting_04.png',
  ],
  sequence: [0, 1, 2, 1, 2, 1, 2, 3],
  frameDuration: Duration(milliseconds: 180),
  still: 0,
  size: Size(436, 436),
  loops: false,
  lead: Duration(milliseconds: 420),
);

/// TILIK looking at something closely, once (see design_source/04_TILIK_Thinking):
/// neutral, curious, magnifier up, thinking, understanding, neutral. In the
/// pack's order and at its own 220 ms each.
///
/// Cropped like [tilikGreetingSprite], so his feet stay in place from idle
/// through all six pictures and back.
const tilikThinkingSprite = TilikSprite(
  frames: [
    'assets/tilik/thinking/tilik_thinking_01.png',
    'assets/tilik/thinking/tilik_thinking_02.png',
    'assets/tilik/thinking/tilik_thinking_static.png',
    'assets/tilik/thinking/tilik_thinking_04.png',
    'assets/tilik/thinking/tilik_thinking_05.png',
    'assets/tilik/thinking/tilik_thinking_06.png',
  ],
  sequence: [0, 1, 2, 3, 4, 5],
  frameDuration: Duration(milliseconds: 220),
  still: 2,
  size: Size(446, 500),
  loops: false,
);

/// The states that have pictures of their own.
const tilikSprites = {
  TilikAnimationState.idle: tilikIdleSprite,
  TilikAnimationState.greeting: tilikGreetingSprite,
  TilikAnimationState.thinking: tilikThinkingSprite,
};

/// Width TILIK takes at [height] in [state]. A state without pictures takes
/// the same width as idle, which also fits the drawn TILIK.
double tilikFigureWidth(double height, [TilikAnimationState state = TilikAnimationState.idle]) =>
    height * (tilikSprites[state] ?? tilikIdleSprite).size.aspectRatio;

/// The size a frame is decoded at. Rounded up to a step of 64 pixels so that
/// TILIKs of nearly the same size share one decoded copy, and never larger
/// than the picture itself.
int tilikDecodeWidth(double width, double devicePixelRatio, Size frame) =>
    math.min(((width * devicePixelRatio) / 64).ceil() * 64, frame.width.toInt());

/// Decodes the pictures of [state] at the size [height] needs, so that TILIK
/// can change to that state without a blank moment. With reduced motion that is
/// only the still one.
void precacheTilik(BuildContext context, TilikAnimationState state, double height) {
  final sprite = tilikSprites[state];
  if (sprite == null) return;
  final width = tilikDecodeWidth(tilikFigureWidth(height, state), MediaQuery.devicePixelRatioOf(context), sprite.size);
  for (final asset in reducedMotion(context) ? [sprite.frames[sprite.still]] : sprite.frames) {
    // A missing picture is handled where it is shown.
    precacheImage(ResizeImage(AssetImage(asset), width: width), context, onError: (_, __) {});
  }
}

/// TILIK as a whole figure in one of his [TilikAnimationState]s.
///
/// A state with pictures plays them: a loop for as long as TILIK is on screen,
/// or once, stopping on the last picture. It pauses by itself when the screen
/// is covered or its tab is hidden, and with reduced motion it shows one still
/// picture and loads no others. A state without pictures, or a picture that
/// cannot be loaded, falls back to the drawn TILIK in the matching pose.
class TilikAnimated extends StatefulWidget {
  const TilikAnimated({
    super.key,
    this.state = TilikAnimationState.idle,
    required this.height,
    this.semanticLabel,
    this.onFinished,
  });

  /// Lets widget tests that wait for the screen to settle switch the loops
  /// off: a looping TILIK never lets it settle. TILIK then shows its still
  /// picture, as with reduced motion. One-shot states still play. Leave it on
  /// in the app.
  @visibleForTesting
  static bool debugLoop = true;

  final TilikAnimationState state;
  final double height;

  /// Read to screen readers instead of the state's description.
  final String? semanticLabel;

  /// Called when a state that plays once has reached its end. Not called for
  /// loops, or while motion is reduced (nothing plays then).
  final VoidCallback? onFinished;

  @override
  State<TilikAnimated> createState() => _TilikAnimatedState();
}

class _TilikAnimatedState extends State<TilikAnimated> with SingleTickerProviderStateMixin {
  /// One clock per TILIK, created the first time it is needed and kept.
  AnimationController? _clock;

  /// Position in the sequence. Only a change of picture rebuilds anything.
  final ValueNotifier<int> _step = ValueNotifier(0);

  TilikSprite? get _sprite => tilikSprites[widget.state];

  bool _animates(TilikSprite sprite) => !reducedMotion(context) && (!sprite.loops || TilikAnimated.debugLoop);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(TilikAnimated old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _step.value = 0;
      _clock?.value = 0;
    }
    _sync();
  }

  /// Runs the clock only when there is something to animate.
  void _sync() {
    final sprite = _sprite;
    if (sprite == null || !_animates(sprite)) {
      _clock?.stop();
      return;
    }
    final clock =
        _clock ??=
            AnimationController(vsync: this)
              ..addListener(_tick)
              ..addStatusListener(_onStatus);
    if (clock.isAnimating) return;
    clock.duration = sprite.duration;
    if (sprite.loops) {
      clock.repeat();
    } else if (!clock.isCompleted) {
      clock.forward();
    }
  }

  void _tick() => _step.value = _sprite?.stepAt(_clock!.value) ?? 0;

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onFinished?.call();
  }

  @override
  void dispose() {
    _clock?.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.getInheritedWidgetOfExactType<AppScope>()?.notifier?.lang ?? Lang.ms;
    final height = widget.height;
    final width = tilikFigureWidth(height, widget.state);
    final sprite = _sprite;
    final drawn = TilikView(expression: widget.state.expression, height: height, bust: false);

    final Widget art;
    if (sprite == null) {
      art = drawn;
    } else {
      final decodeWidth = tilikDecodeWidth(width, MediaQuery.devicePixelRatioOf(context), sprite.size);
      Widget frame(int i) => Image.asset(
        sprite.frames[i],
        width: width,
        height: height,
        fit: BoxFit.contain,
        cacheWidth: decodeWidth,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => drawn,
      );
      art =
          !_animates(sprite)
              ? frame(sprite.still)
              : ValueListenableBuilder<int>(
                valueListenable: _step,
                builder: (context, step, _) {
                  final current = sprite.sequence[math.min(step, sprite.sequence.length - 1)];
                  // Every picture stays in the tree, so each is decoded once and
                  // the switch from one to the next never flickers.
                  return Stack(
                    children: [
                      for (var i = 0; i < sprite.frames.length; i++)
                        Opacity(opacity: i == current ? 1 : 0, child: frame(i)),
                    ],
                  );
                },
              );
    }

    return Semantics(
      image: true,
      label: widget.semanticLabel ?? widget.state.description.of(lang),
      child: ExcludeSemantics(child: RepaintBoundary(child: SizedBox(width: width, height: height, child: art))),
    );
  }
}
