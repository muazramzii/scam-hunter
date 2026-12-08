import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'celebration.dart';
import 'tilik_expression.dart';
import 'tilik_view.dart';

/// Where the four frames of TILIK's celebration live (see design_source/).
const celebrateFrameAssets = [
  'assets/tilik/celebrate/tilik_celebrate_0.png',
  'assets/tilik/celebrate/tilik_celebrate_1.png',
  'assets/tilik/celebrate/tilik_celebrate_2.png',
  'assets/tilik/celebrate/tilik_celebrate_3.png',
];

const _frameSize = Size(562, 443);
const _frameMs = 500;
const _enterMs = 280;
const _exitMs = 280;

/// How long a still image stays up when motion is reduced.
const _stillMs = 2200;

/// The cheering pose: used whenever only one picture is shown.
const _peakFrame = 3;

/// Order the frames play in: once through, and a longer cheer for big moments.
List<int> frameSequence({required bool strong}) => strong ? const [0, 1, 2, 3, 2, 3] : const [0, 1, 2, 3];

/// Width of TILIK in Home's daily challenge card.
double _bannerWidth(BuildContext context) => math.min(104.0, MediaQuery.sizeOf(context).width * 0.28);

/// The size a frame is decoded at, so it takes no more memory than it needs.
int _decodeWidth(BuildContext context, double width) =>
    math.min((width * MediaQuery.devicePixelRatioOf(context)).round(), _frameSize.width.toInt());

/// Decodes the frames Home's banner will need, so that TILIK is there as soon
/// as the bubble is. Call it while the reward is waiting to be claimed.
void precacheCelebrationBanner(BuildContext context) {
  final decodeWidth = _decodeWidth(context, _bannerWidth(context));
  for (final asset in celebrateFrameAssets) {
    // A missing picture is handled where it is shown.
    precacheImage(ResizeImage(AssetImage(asset), width: decodeWidth), context, onError: (_, __) {});
  }
}

/// Total time of one celebration, including the wait before it appears.
Duration celebrationDuration(CelebrationEvent e, {required bool reducedMotion}) {
  final play = reducedMotion ? _stillMs : _enterMs + frameSequence(strong: e.kind.strong).length * _frameMs + _exitMs;
  return e.lead + Duration(milliseconds: play);
}

/// The level-up cheer inside Home's daily challenge card: TILIK and a speech
/// bubble take the place of [child] while it plays, then [child] comes back.
/// It is part of the layout, so it covers nothing.
///
/// If another screen covers Home, or the card goes away, the celebration is
/// dropped rather than replayed later.
class CelebrationBanner extends StatefulWidget {
  const CelebrationBanner({super.key, required this.child});

  final Widget child;

  @override
  State<CelebrationBanner> createState() => _CelebrationBannerState();
}

class _CelebrationBannerState extends State<CelebrationBanner> {
  CelebrationController? _controller;

  /// The event the scroll has already been adjusted for.
  String? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= context.appRead.celebrations;
  }

  /// The cheer is taller than what it replaces, so scroll just far enough to see all of it.
  void _keepInView({required bool still}) {
    if (!mounted || !(_controller?.active?.onHome ?? false)) return;
    Scrollable.ensureVisible(
      context,
      duration: still ? Duration.zero : Motion.medium,
      curve: Motion.decelerate,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  void dispose() {
    // Notifying while the tree is being taken apart is not allowed, so wait a beat.
    final c = _controller;
    if (c != null && (c.active?.onHome ?? false)) scheduleMicrotask(c.cancel);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller ?? context.appRead.celebrations;
    final still = reducedMotion(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final event = controller.active;
        final onTop = ModalRoute.of(context)?.isCurrent ?? true;
        final mine = event != null && event.onHome;
        if (mine && !onTop) scheduleMicrotask(controller.cancel);
        final content =
            mine && onTop
                ? _CelebrationPlayer(
                  key: ValueKey(event.id),
                  event: event,
                  onDone: () => controller.finish(event.id),
                  builder: (context, moment) => _Cheer(event: event, moment: moment),
                )
                : widget.child;
        if (mine && onTop && _shown != event.id) {
          _shown = event.id;
          WidgetsBinding.instance.addPostFrameCallback((_) => _keepInView(still: still));
        }
        // With reduced motion the card simply changes size. (AnimatedSize with a
        // zero duration is not allowed: it fails during layout.)
        if (still) return content;
        return AnimatedSize(
          duration: Motion.medium,
          curve: Motion.decelerate,
          alignment: Alignment.topLeft,
          child: content,
        );
      },
    );
  }
}

/// TILIK beside the caption, rising in and fading out.
class _Cheer extends StatelessWidget {
  const _Cheer({required this.event, required this.moment});

  final CelebrationEvent event;
  final _Moment moment;

  @override
  Widget build(BuildContext context) {
    final width = _bannerWidth(context);
    final caption = event.kind.caption.of(context.app.lang);
    final content = Semantics(
      liveRegion: true,
      label: caption,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _Frames(current: moment.frame, width: width),
            const SizedBox(width: 8),
            Expanded(child: SpeechBubble(text: caption)),
          ],
        ),
      ),
    );
    if (moment.reduced) return content;
    return Opacity(
      opacity: moment.enter * (1 - moment.exit),
      // A short rise on the way in; the size does not change.
      child: Transform.translate(offset: Offset(0, (1 - moment.enter) * 10), child: content),
    );
  }
}

/// TILIK's own place on a screen: calm while waiting, cheering when the screen's
/// celebration plays, calm again afterwards. It is part of the layout, so it
/// covers nothing. With reduced motion it is one still, cheering picture.
///
/// If it starts out of sight (a small screen with large text), the cheer waits
/// until the player has scrolled to it.
class CelebrationSlot extends StatefulWidget {
  const CelebrationSlot({super.key, required this.width});

  final double width;

  @override
  State<CelebrationSlot> createState() => _CelebrationSlotState();
}

// Kept alive so that scrolling away and back cannot start the cheer again.
class _CelebrationSlotState extends State<CelebrationSlot> with AutomaticKeepAliveClientMixin {
  ScrollPosition? _position;
  bool _seen = false;

  /// True when the player had to scroll to find TILIK: then there is no wait.
  bool _scrolledTo = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seen) return;
    _position?.removeListener(_lookAfterScroll);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_lookAfterScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _look(scrolled: false));
  }

  @override
  void dispose() {
    _position?.removeListener(_lookAfterScroll);
    super.dispose();
  }

  // The new scroll offset is only laid out on the next frame.
  void _lookAfterScroll() => WidgetsBinding.instance.addPostFrameCallback((_) => _look(scrolled: true));

  /// Marks the slot as seen once most of it is inside the scrolling area.
  void _look({required bool scrolled}) {
    if (!mounted || _seen) return;
    final box = context.findRenderObject();
    final area = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box is RenderBox && area is RenderBox) {
      if (!box.hasSize || !area.hasSize) return;
      final mine = box.localToGlobal(Offset.zero) & box.size;
      final shown = mine.intersect(area.localToGlobal(Offset.zero) & area.size);
      if (shown.height < mine.height * 0.6) return;
    }
    _position?.removeListener(_lookAfterScroll);
    setState(() {
      _seen = true;
      _scrolledTo = scrolled;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = context.appRead.celebrations;
    final still = reducedMotion(context);
    final rest = _Frames(current: still ? _peakFrame : 0, width: widget.width);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final event = controller.active;
        if (!_seen || event == null || event.onHome) return rest;
        return _CelebrationPlayer(
          key: ValueKey(event.id),
          event: _scrolledTo ? event.withLead(Duration.zero) : event,
          onDone: () => controller.finish(event.id),
          builder: (context, moment) => _Frames(current: still ? _peakFrame : moment.frame, width: widget.width),
        );
      },
    );
  }
}

/// Where a celebration is at a given instant.
class _Moment {
  const _Moment({required this.reduced, this.frame = 0, this.enter = 1, this.exit = 0});

  final bool reduced;
  final int frame;

  /// 0 to 1 while arriving, and 0 to 1 while leaving.
  final double enter;
  final double exit;
}

/// The clock of one celebration, run once from start to finish.
class _CelebrationPlayer extends StatefulWidget {
  const _CelebrationPlayer({super.key, required this.event, required this.onDone, required this.builder});

  final CelebrationEvent event;
  final VoidCallback onDone;
  final Widget Function(BuildContext context, _Moment moment) builder;

  @override
  State<_CelebrationPlayer> createState() => _CelebrationPlayerState();
}

class _CelebrationPlayerState extends State<_CelebrationPlayer> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late bool _reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    _reduced = reducedMotion(context);
    // This controller is also the clock for how long TILIK stays up, so the
    // system's "remove animations" setting must not shorten it: without
    // `preserve` the still picture would only flash past.
    final c = AnimationController(
      vsync: this,
      duration: celebrationDuration(widget.event, reducedMotion: _reduced),
      animationBehavior: AnimationBehavior.preserve,
    );
    c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    _controller = c..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  _Moment _momentAt(double value) {
    final t = value * _controller!.duration!.inMilliseconds - widget.event.lead.inMilliseconds;
    if (t < 0) return _Moment(reduced: _reduced, frame: _reduced ? _peakFrame : 0, enter: _reduced ? 1 : 0);
    if (_reduced) return const _Moment(reduced: true, frame: _peakFrame);
    final sequence = frameSequence(strong: widget.event.kind.strong);
    final playMs = _enterMs + sequence.length * _frameMs;
    return _Moment(
      reduced: false,
      frame: sequence[((t - _enterMs) / _frameMs).floor().clamp(0, sequence.length - 1)],
      enter: Motion.decelerate.transform((t / _enterMs).clamp(0.0, 1.0)),
      exit: Curves.easeIn.transform(((t - playMs) / _exitMs).clamp(0.0, 1.0)),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller!,
    builder: (context, _) => widget.builder(context, _momentAt(_controller!.value)),
  );
}

/// TILIK's four celebration pictures, showing one of them.
class _Frames extends StatelessWidget {
  const _Frames({required this.current, required this.width});

  final int current;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * _frameSize.height / _frameSize.width;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          for (var i = 0; i < celebrateFrameAssets.length; i++)
            // All four are kept in the tree so each is decoded once, and only
            // the current one is visible: no flicker between frames.
            Opacity(
              opacity: i == current ? 1 : 0,
              child: Image.asset(
                celebrateFrameAssets[i],
                width: width,
                height: height,
                fit: BoxFit.contain,
                cacheWidth: _decodeWidth(context, width),
                gaplessPlayback: true,
                excludeFromSemantics: true,
                // If a frame cannot be loaded, the drawn TILIK celebrates instead.
                errorBuilder:
                    (_, __, ___) => TilikView(expression: TilikExpression.celebrating, height: height, bust: false),
              ),
            ),
        ],
      ),
    );
  }
}
