import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// Shared motion building blocks.
///
/// Every helper honours reduced motion (`MediaQuery.disableAnimations`, which
/// the app sets from both the Android setting and the player's own setting):
/// movement is dropped and content appears in its final state. Delays live
/// inside each animation's own timeline (no timers), so nothing fires after a
/// page closes and animations pause with the page's tickers.

bool reducedMotion(BuildContext context) => MediaQuery.of(context).disableAnimations;

/// Runs [controller] over `delay + duration` and returns the eased progress of
/// the part after the delay.
Animation<double> _delayed(AnimationController controller, Duration delay, Duration duration, Curve curve) {
  final total = delay + duration;
  controller.duration = total;
  final start = total.inMicroseconds == 0 ? 0.0 : delay.inMicroseconds / total.inMicroseconds;
  return CurvedAnimation(parent: controller, curve: Interval(start, 1, curve: curve));
}

/// Calls [onPageArrived] once, when the page this widget is on has finished
/// coming in (straight away if it already has), so that something worth
/// noticing is not lost in the page transition.
mixin PageArrival<T extends StatefulWidget> on State<T> {
  Animation<double>? _incoming;
  bool _checked = false;

  /// May be called while the widget is first being built.
  void onPageArrived();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_checked) return;
    _checked = true;
    final route = ModalRoute.of(context);
    final page = route?.animation;
    // For its first frame a new page is laid out unseen to measure shared
    // elements, and says it is completed although it has not started.
    if (page == null || (page.isCompleted && !route!.offstage)) {
      onPageArrived();
    } else {
      _incoming = page..addStatusListener(_onPageStatus);
    }
  }

  void _onPageStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _incoming?.removeStatusListener(_onPageStatus);
    _incoming = null;
    onPageArrived();
  }

  @override
  void dispose() {
    _incoming?.removeStatusListener(_onPageStatus);
    super.dispose();
  }
}

/// Fades a child in while it rises a short distance, once, when first built.
/// Content is laid out from the start, so it never blocks taps or scrolling.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 16),
    this.duration = Motion.medium,
    this.enabled = true,
  });

  /// Delay for item [index] in a staggered list, capped so long lists never wait.
  static Duration stagger(int index, {int stepMs = 60, int maxMs = 360}) =>
      Duration(milliseconds: math.min(index * stepMs, maxMs));

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  /// When false the child simply appears (e.g. content already seen once).
  /// Only read on first build, so turning it off never cuts a reveal short.
  final bool enabled;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.delay + widget.duration);
  late final Animation<double> _t = _delayed(_c, widget.delay, widget.duration, Motion.decelerate);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.enabled || reducedMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder:
          (context, child) => Opacity(
            opacity: _t.value,
            child: Transform.translate(offset: widget.offset * (1 - _t.value), child: child),
          ),
      child: widget.child,
    );
  }
}

/// A number that rolls to its new value. It starts from [from] on first build
/// and later rolls from the old value to the new one, but only while it is on
/// screen: a change made behind another page plays when the player returns.
class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.style,
    this.from,
    this.format,
    this.duration = const Duration(milliseconds: 700),
    this.delay = Duration.zero,
  });

  final int value;
  final TextStyle style;

  /// Starting value on first build; null shows [value] straight away.
  final int? from;
  final String Function(int v)? format;
  final Duration duration;
  final Duration delay;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: 1,
    duration: widget.delay + widget.duration,
  );
  late final Animation<double> _t = _delayed(_c, widget.delay, widget.duration, Motion.standard);
  late int _from = widget.from ?? widget.value;
  late int _to = widget.from ?? widget.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CountUp old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    // TickerMode is off while this page is covered or on a hidden tab.
    if (!TickerMode.of(context) || widget.value == _to) return;
    if (reducedMotion(context)) {
      _from = _to = widget.value;
      _c.value = 1;
      return;
    }
    _from = _current;
    _to = widget.value;
    _c.forward(from: 0);
  }

  int get _current => (_from + (_to - _from) * _t.value).round();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = widget.format ?? (v) => '$v';
    return AnimatedBuilder(
      animation: _t,
      builder:
          (context, _) => Text(
            fmt(_current),
            style: widget.style.copyWith(fontFeatures: T.tabular),
            semanticsLabel: fmt(widget.value),
          ),
    );
  }
}

/// Gives its child a short, damped horizontal shake each time [trigger]
/// changes (and once when first shown). Says "not quite" without punishing.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child, this.distance = 6});

  final Object? trigger;
  final Widget child;
  final double distance;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _play();
  }

  void _play() {
    if (widget.trigger == null || reducedMotion(context)) return;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        final dx = math.sin(t * math.pi * 4) * (1 - t) * widget.distance;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

/// Pops its child in with a small overshoot when first built.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero, this.from = 0.6, this.fade = true});
  final Widget child;
  final Duration delay;
  final double from;

  /// Fade in as well as scale. Off for elements that must stay visible
  /// (e.g. a navigation icon), which only get the scale.
  final bool fade;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.delay + Motion.medium);
  late final Animation<double> _t = _delayed(_c, widget.delay, Motion.medium, Curves.easeOutBack);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    reducedMotion(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) {
        final s = widget.from + (1 - widget.from) * _t.value;
        final scaled = Transform.scale(scale: s, child: child);
        return widget.fade ? Opacity(opacity: _t.value.clamp(0.0, 1.0), child: scaled) : scaled;
      },
      child: widget.child,
    );
  }
}

/// One gentle "look here" breath, played once after [delay]. Never loops.
class AttentionPulse extends StatefulWidget {
  const AttentionPulse({super.key, required this.child, this.delay = const Duration(milliseconds: 1600)});
  final Widget child;
  final Duration delay;

  @override
  State<AttentionPulse> createState() => _AttentionPulseState();
}

class _AttentionPulseState extends State<AttentionPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + const Duration(milliseconds: 650),
  );
  late final Animation<double> _t = _delayed(_c, widget.delay, const Duration(milliseconds: 650), Curves.linear);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!reducedMotion(context)) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) => Transform.scale(scale: 1 + 0.03 * math.sin(_t.value * math.pi), child: child),
      child: widget.child,
    );
  }
}

/// A check mark drawn on a filled circle: the circle grows, then the stroke draws.
class AnimatedCheck extends StatefulWidget {
  const AnimatedCheck({super.key, this.size = 24, this.color = C.success, this.delay = Duration.zero});
  final double size;
  final Color color;
  final Duration delay;

  @override
  State<AnimatedCheck> createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<AnimatedCheck> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + const Duration(milliseconds: 520),
  );
  late final Animation<double> _t = _delayed(_c, widget.delay, const Duration(milliseconds: 520), Curves.linear);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    reducedMotion(context) ? _c.value = 1 : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, _) => CustomPaint(painter: _CheckPainter(_t.value, widget.color)),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final circleT = Curves.easeOutBack.transform((t / 0.45).clamp(0.0, 1.0));
    canvas.drawCircle(Offset(s / 2, s / 2), s / 2 * circleT, Paint()..color = color);

    final strokeT = Curves.easeOutCubic.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0));
    if (strokeT <= 0) return;
    final path =
        Path()
          ..moveTo(s * 0.28, s * 0.52)
          ..lineTo(s * 0.44, s * 0.67)
          ..lineTo(s * 0.73, s * 0.37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * strokeT),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t || old.color != color;
}

/// A short burst of paper flecks in the app's own inks, falling once from the
/// top of its box. About 1.3 s, no loop, never intercepts touches.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.count = 30, this.delay = const Duration(milliseconds: 250)});
  final int count;
  final Duration delay;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.delay + const Duration(milliseconds: 1300),
  );
  late final Animation<double> _t = _delayed(_c, widget.delay, const Duration(milliseconds: 1300), Curves.linear);
  late final List<_Fleck> _flecks;
  bool _started = false;
  bool _skip = false;

  // Paper flecks in the poster's own inks: yellow, sky and ink, plus the
  // success green (the burst only marks a correct verdict). Red stays
  // reserved for SCAM.
  static const _inks = [C.accent, C.sky, C.ink, C.successFill, C.accent];

  @override
  void initState() {
    super.initState();
    final rnd = math.Random();
    // Flecks start along the top edge of the box and only fall (a slight lift
    // at most), so they never travel above the box into the text over it.
    _flecks = List.generate(widget.count, (i) {
      return _Fleck(
        x0: 0.08 + rnd.nextDouble() * 0.84,
        vx: (rnd.nextDouble() - 0.5) * 0.25,
        vy: -0.08 + rnd.nextDouble() * 0.3,
        spin: (rnd.nextDouble() - 0.5) * 12,
        w: 5 + rnd.nextDouble() * 4,
        h: 3 + rnd.nextDouble() * 3,
        color: _inks[i % _inks.length],
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _skip = reducedMotion(context);
    if (!_skip) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_skip) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _t,
          builder:
              (context, _) =>
                  _t.value == 0 || _t.value == 1
                      ? const SizedBox.expand()
                      : CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_flecks, _t.value)),
        ),
      ),
    );
  }
}

class _Fleck {
  const _Fleck({
    required this.x0,
    required this.vx,
    required this.vy,
    required this.spin,
    required this.w,
    required this.h,
    required this.color,
  });
  final double x0, vx, vy, spin, w, h;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.flecks, this.t);
  final List<_Fleck> flecks;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const gravity = 1.4;
    final fade = t < 0.65 ? 1.0 : 1 - (t - 0.65) / 0.35;
    for (final f in flecks) {
      // Positions are fractions of the box: start at the top edge, then fall.
      final x = (f.x0 + f.vx * t) * size.width;
      final y = (0.02 + f.vy * t + 0.5 * gravity * t * t) * size.height * 0.7;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(f.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: f.w, height: f.h),
          const Radius.circular(1),
        ),
        Paint()..color = f.color.withValues(alpha: 0.85 * fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
