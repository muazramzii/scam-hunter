import 'package:flutter/material.dart';

import 'tokens.dart';

enum BubbleTail { left, bottomLeft, bottomRight, none }

/// A comic speech bubble: 2px ink outline, a simple tail toward the speaker,
/// and an optional speaker label. Text stays in the reading font so long
/// sentences remain easy to read at any text size.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.text,
    this.speaker,
    this.tail = BubbleTail.left,
    this.fill = C.surface,
    this.style,
    this.maxLines,
  });

  final String text;
  final String? speaker;
  final BubbleTail tail;
  final Color fill;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(R.bubble),
        border: Border.all(color: C.ink, width: Stroke.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (speaker != null) ...[
            Text(speaker!, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
          ],
          Text(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: style ?? T.body.copyWith(fontSize: 15.5, height: 1.38),
          ),
        ],
      ),
    );
    if (tail == BubbleTail.none) return bubble;
    final bottom = tail == BubbleTail.bottomLeft || tail == BubbleTail.bottomRight;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: EdgeInsets.only(left: tail == BubbleTail.left ? 8 : 0, bottom: bottom ? 9 : 0), child: bubble),
        if (tail == BubbleTail.left)
          Positioned(
            left: 0,
            top: 16,
            width: 14,
            height: 18,
            child: CustomPaint(painter: _TailPainter(fill: fill, side: tail)),
          )
        else
          Positioned(
            bottom: 0,
            left: tail == BubbleTail.bottomLeft ? 22 : null,
            right: tail == BubbleTail.bottomRight ? 22 : null,
            width: 18,
            height: 11,
            child: CustomPaint(painter: _TailPainter(fill: fill, side: tail)),
          ),
      ],
    );
  }
}

/// The tail covers the bubble's outline where it joins, and only its two
/// outer edges are inked.
class _TailPainter extends CustomPainter {
  _TailPainter({required this.fill, required this.side});
  final Color fill;
  final BubbleTail side;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final Path closed;
    final Path edges;
    if (side == BubbleTail.left) {
      // Tip points left; the base sits inside the bubble's left edge.
      closed =
          Path()
            ..moveTo(w + 1.5, 1)
            ..lineTo(1, h * 0.55)
            ..lineTo(w + 1.5, h - 1)
            ..close();
      edges =
          Path()
            ..moveTo(w + 1.5, 1)
            ..lineTo(1, h * 0.55)
            ..lineTo(w + 1.5, h - 1);
    } else {
      final toLeft = side == BubbleTail.bottomLeft;
      closed =
          Path()
            ..moveTo(1, -1.5)
            ..lineTo(toLeft ? 2 : w - 2, h)
            ..lineTo(w - 1, -1.5)
            ..close();
      edges =
          Path()
            ..moveTo(1, -1.5)
            ..lineTo(toLeft ? 2 : w - 2, h)
            ..lineTo(w - 1, -1.5);
    }
    canvas.drawPath(closed, Paint()..color = fill);
    canvas.drawPath(
      edges,
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = Stroke.line
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.fill != fill || old.side != side;
}
