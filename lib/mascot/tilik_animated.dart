import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../state/app_scope.dart';
import '../ui/motion.dart';
import 'tilik_expression.dart';
import 'tilik_view.dart';

/// The states TILIK can be animated in. Only [idle] has its own pictures so
/// far; the others are drawn by the vector [TilikView] until theirs are added
/// to [tilikSprites].
enum TilikAnimationState {
  idle(TilikExpression.idle),
  celebrating(TilikExpression.celebrating),
  thinking(TilikExpression.thinking),
  surprised(TilikExpression.surprised),
  warning(TilikExpression.warning);

  const TilikAnimationState(this.expression);

  /// The drawn pose used while this state has no pictures. Its description is
  /// what screen readers hear.
  final TilikExpression expression;
}

/// A looping picture sequence for one state.
class TilikSprite {
  const TilikSprite({
    required this.frames,
    required this.sequence,
    required this.frameDuration,
    required this.still,
    required this.size,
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

  Duration get loop => frameDuration * sequence.length;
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

/// The states that have pictures of their own.
const tilikSprites = {TilikAnimationState.idle: tilikIdleSprite};

/// Width of the whole figure at [height]; the same for the pictures and the drawn TILIK.
double tilikFigureWidth(double height) => height * tilikIdleSprite.size.width / tilikIdleSprite.size.height;

/// The size a frame is decoded at. Rounded up to a step of 64 pixels so that
/// TILIKs of nearly the same size share one decoded copy, and never larger
/// than the picture itself.
int tilikDecodeWidth(double width, double devicePixelRatio, Size frame) =>
    math.min(((width * devicePixelRatio) / 64).ceil() * 64, frame.width.toInt());

/// TILIK as a whole figure in one of his [TilikAnimationState]s.
///
/// A state with pictures loops them for as long as TILIK is on screen. It
/// pauses by itself when the screen is covered or its tab is hidden, and with
/// reduced motion it shows one still picture and loads no others. A state
/// without pictures, or a picture that cannot be loaded, falls back to the
/// drawn TILIK in the matching pose.
class TilikAnimated extends StatefulWidget {
  const TilikAnimated({super.key, this.state = TilikAnimationState.idle, required this.height, this.semanticLabel});

  /// Lets widget tests that wait for the screen to settle switch the loops
  /// off: a looping TILIK never lets it settle. TILIK then shows its still
  /// picture, as with reduced motion. Leave it on in the app.
  @visibleForTesting
  static bool debugLoop = true;

  final TilikAnimationState state;
  final double height;

  /// Read to screen readers instead of the state's description.
  final String? semanticLabel;

  @override
  State<TilikAnimated> createState() => _TilikAnimatedState();
}

class _TilikAnimatedState extends State<TilikAnimated> with SingleTickerProviderStateMixin {
  /// One clock per TILIK, created the first time it is needed and kept.
  AnimationController? _clock;

  /// Position in the sequence. Only a change of picture rebuilds anything.
  final ValueNotifier<int> _step = ValueNotifier(0);

  TilikSprite? get _sprite => tilikSprites[widget.state];

  bool get _animates => TilikAnimated.debugLoop && !reducedMotion(context);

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
    if (sprite == null || !_animates) {
      _clock?.stop();
      return;
    }
    final clock = _clock ??= AnimationController(vsync: this)..addListener(_tick);
    if (clock.duration != sprite.loop) clock.duration = sprite.loop;
    if (!clock.isAnimating) clock.repeat();
  }

  void _tick() {
    final n = _sprite?.sequence.length ?? 1;
    _step.value = math.min((_clock!.value * n).floor(), n - 1);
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
    final width = tilikFigureWidth(height);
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
          !_animates
              ? frame(sprite.still)
              : ValueListenableBuilder<int>(
                valueListenable: _step,
                builder: (context, step, _) {
                  final current = sprite.sequence[step];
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
      label: widget.semanticLabel ?? widget.state.expression.description.of(lang),
      child: ExcludeSemantics(child: RepaintBoundary(child: SizedBox(width: width, height: height, child: art))),
    );
  }
}
