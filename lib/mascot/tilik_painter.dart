import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/tokens.dart';
import 'tilik_expression.dart';

/// Draws TILIK, a friendly Malayan tapir (Tapirus indicus).
///
/// The species traits stay in every pose, because they are what makes him a
/// tapir and not a raccoon or a cat:
/// - a short, flexible proboscis hanging over the mouth,
/// - a heavy rounded body with short sturdy legs,
/// - small round ears with white rims,
/// - the saddle: dark head, shoulders and hindquarters with a broad white
///   middle and a clear edge between the two,
/// - a tiny round tail (no rings).
///
/// The costume (yellow scarf, sky-blue satchel, magnifier) never covers the
/// proboscis or the saddle. Flat colours, one ink outline, no gradients.
class TilikPainter extends CustomPainter {
  TilikPainter({required this.expression, this.bust = false});

  final TilikExpression expression;

  /// Head and shoulders only, for small portraits.
  final bool bust;

  static const _full = Rect.fromLTWH(0, 0, 240, 300);
  static const _bustBox = Rect.fromLTWH(14, 0, 212, 206);

  static const _fur = Color(0xFF45423E);
  static const _muzzle = Color(0xFF746E66);
  static const _saddle = Color(0xFFFBF8F0);
  static const _tongue = Color(0xFFF28B82);
  static const _pupil = C.ink;

  late double _line;

  @override
  void paint(Canvas canvas, Size size) {
    final box = bust ? _bustBox : _full;
    final scale = math.min(size.width / box.width, size.height / box.height);
    _line = math.max(3.4, 2.4 / scale);
    canvas.save();
    canvas.translate(
      (size.width - box.width * scale) / 2 - box.left * scale,
      (size.height - box.height * scale) / 2 - box.top * scale,
    );
    canvas.scale(scale);
    canvas.clipRect(bust ? box : box.inflate(40));

    _drawTail(canvas);
    _drawLegs(canvas);
    _drawTorso(canvas);
    _drawSatchel(canvas);
    _drawHead(canvas);
    _drawScarf(canvas);
    _drawArms(canvas);
    _drawProps(canvas);
    if (bust) {
      // The portrait is cut off on purpose: TILIK peeks over a ground line.
      final y = box.bottom - _line / 2;
      canvas.drawLine(Offset(box.left, y), Offset(box.right, y), _ink);
    }
    canvas.restore();
  }

  // ---- Helpers ---------------------------------------------------------------

  Paint get _ink =>
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = _line
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;

  Paint _fill(Color c) => Paint()..color = c;

  void _shape(Canvas canvas, Path p, Color fill, {bool outline = true}) {
    canvas.drawPath(p, _fill(fill));
    if (outline) canvas.drawPath(p, _ink);
  }

  void _oval(Canvas canvas, Offset c, double rx, double ry, Color fill, {double angle = 0, bool outline = true}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final r = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
    canvas.drawOval(r, _fill(fill));
    if (outline) canvas.drawOval(r, _ink);
    canvas.restore();
  }

  /// A limb: ink outline underneath, fur on top, so joints stay clean.
  void _limb(Canvas canvas, List<Offset> pts, {double width = 25}) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    final base =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      path,
      base
        ..color = C.ink
        ..strokeWidth = width + _line * 2,
    );
    canvas.drawPath(
      path,
      base
        ..color = _fur
        ..strokeWidth = width,
    );
  }

  void _hoof(Canvas canvas, Offset c, {double r = 14}) {
    canvas.drawCircle(c, r, _fill(_fur));
    canvas.drawCircle(c, r, _ink);
    // Three small toe marks: tapirs have hooves, not paws.
    final toe =
        Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line * 0.6
          ..strokeCap = StrokeCap.round;
    for (final dx in [-r * 0.42, 0.0, r * 0.42]) {
      canvas.drawLine(c + Offset(dx, r * 0.2), c + Offset(dx, r * 0.62), toe);
    }
  }

  // ---- Body ------------------------------------------------------------------

  void _drawTail(Canvas canvas) {
    _oval(canvas, const Offset(54, 262), 10, 10, _fur);
  }

  void _drawLegs(Canvas canvas) {
    for (final x in [82.0, 130.0]) {
      final leg = RRect.fromRectAndRadius(Rect.fromLTWH(x, 250, 34, 44), const Radius.circular(14));
      canvas.drawRRect(leg, _fill(_fur));
      canvas.drawRRect(leg, _ink);
      // Short yellow boots: part of the detective outfit, below the saddle.
      final boot = RRect.fromRectAndCorners(
        Rect.fromLTWH(x - 3, 278, 40, 18),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
        bottomLeft: const Radius.circular(10),
        bottomRight: const Radius.circular(12),
      );
      canvas.drawRRect(boot, _fill(C.accent));
      canvas.drawRRect(boot, _ink);
    }
  }

  void _drawTorso(Canvas canvas) {
    final torso = Path()..addOval(Rect.fromCenter(center: const Offset(121, 222), width: 132, height: 124));
    canvas.drawPath(torso, _fill(_fur));

    // The saddle: a broad white band between a dark chest and dark hindquarters.
    canvas.save();
    canvas.clipPath(torso);
    final band =
        Path()
          ..moveTo(40, 198)
          ..quadraticBezierTo(121, 178, 202, 198)
          ..lineTo(202, 236)
          ..quadraticBezierTo(121, 254, 40, 236)
          ..close();
    canvas.drawPath(band, _fill(_saddle));
    final edge = _ink..strokeWidth = _line * 0.75;
    canvas.drawPath(band, edge);
    canvas.restore();
    canvas.drawPath(torso, _ink);
  }

  void _drawSatchel(Canvas canvas) {
    // A thin strap across the white saddle, with the bag at the hip.
    final strap =
        Path()
          ..moveTo(82, 170)
          ..quadraticBezierTo(112, 214, 168, 254);
    canvas.drawPath(
      strap,
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    canvas.save();
    canvas.translate(172, 256);
    canvas.rotate(0.14);
    final bag = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 46, height: 36),
      const Radius.circular(8),
    );
    canvas.drawRRect(bag, _fill(C.sky));
    canvas.drawRRect(bag, _ink);
    final flap =
        Path()
          ..moveTo(-23, -2)
          ..lineTo(23, -2)
          ..lineTo(23, -10)
          ..arcToPoint(const Offset(15, -18), radius: const Radius.circular(8), clockwise: false)
          ..lineTo(-15, -18)
          ..arcToPoint(const Offset(-23, -10), radius: const Radius.circular(8), clockwise: false)
          ..close();
    canvas.drawPath(flap, _fill(C.accent));
    canvas.drawPath(flap, _ink);
    canvas.drawCircle(const Offset(0, -2), 4.2, _fill(C.ink));
    canvas.restore();
  }

  void _drawScarf(Canvas canvas) {
    final tail =
        Path()
          ..moveTo(122, 160)
          ..lineTo(146, 162)
          ..lineTo(150, 196)
          ..lineTo(128, 190)
          ..close();
    _shape(canvas, tail, C.accent);
    final band =
        Path()
          ..moveTo(62, 146)
          ..quadraticBezierTo(112, 168, 168, 142)
          ..lineTo(174, 156)
          ..quadraticBezierTo(116, 186, 58, 162)
          ..close();
    _shape(canvas, band, C.accent);
    _oval(canvas, const Offset(138, 163), 13, 12, C.accent, angle: -0.2);
    // Stripes so the scarf reads as knitted, not as a plain band.
    final stripe =
        Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line * 0.6
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(84, 154), const Offset(85, 168), stripe);
    canvas.drawLine(const Offset(104, 160), const Offset(105, 173), stripe);
    canvas.drawLine(const Offset(124, 160), const Offset(125, 172), stripe);
    canvas.drawLine(const Offset(131, 172), const Offset(139, 190), stripe);
  }

  // ---- Head ------------------------------------------------------------------

  void _drawHead(Canvas canvas) {
    // Ears first, behind the head: small, round, with white rims.
    for (final e in [(const Offset(64, 40), 19.0), (const Offset(140, 30), 17.0)]) {
      canvas.drawCircle(e.$1, e.$2, _fill(_saddle));
      canvas.drawCircle(e.$1, e.$2, _ink);
      canvas.drawCircle(e.$1 + const Offset(0, 3.6), e.$2 - 5.6, _fill(_fur));
    }

    // Dark, heavy head.
    final head = Rect.fromCenter(center: const Offset(108, 90), width: 128, height: 116);
    canvas.drawOval(head, _fill(_fur));
    canvas.drawOval(head, _ink);

    // Lower jaw sits under the snout so the mouth has room to open.
    _oval(canvas, const Offset(150, 140), 34, 17, _muzzle, angle: 0.08);

    _drawProboscis(canvas);
    _drawMouth(canvas);
    _drawEyes(canvas);
  }

  /// The snout runs forward from the brow and its tip hangs over the mouth:
  /// a short flexible proboscis, never a long elephant trunk.
  void _drawProboscis(Canvas canvas) {
    final snout =
        Path()
          ..moveTo(118, 96)
          ..cubicTo(146, 82, 184, 84, 198, 104)
          ..cubicTo(206, 118, 198, 134, 186, 132)
          ..cubicTo(178, 130, 172, 124, 162, 124)
          ..lineTo(136, 122)
          ..cubicTo(122, 116, 114, 108, 118, 96)
          ..close();
    _shape(canvas, snout, _muzzle);
    // Two soft folds on the flexible tip.
    final folds = _ink..strokeWidth = _line * 0.6;
    canvas.drawPath(
      Path()
        ..moveTo(172, 90)
        ..quadraticBezierTo(182, 104, 178, 122),
      folds,
    );
    canvas.drawPath(
      Path()
        ..moveTo(158, 88)
        ..quadraticBezierTo(166, 102, 162, 116),
      folds,
    );
    canvas.drawCircle(const Offset(192, 106), 3.6, _fill(C.ink));
    canvas.drawCircle(const Offset(196, 118), 2.9, _fill(C.ink));
  }

  void _drawMouth(Canvas canvas) {
    final m = _ink..strokeWidth = _line * 0.95;
    switch (expression) {
      case TilikExpression.happy:
      case TilikExpression.celebrating:
      case TilikExpression.foundClue:
      case TilikExpression.legitimate:
        _openMouth(canvas, big: expression == TilikExpression.celebrating);
      case TilikExpression.surprised:
        _oval(canvas, const Offset(150, 142), 9, 11, C.ink);
      case TilikExpression.thinking:
      case TilikExpression.suspicious:
      case TilikExpression.warning:
        canvas.drawPath(
          Path()
            ..moveTo(130, 138)
            ..quadraticBezierTo(150, 141, 172, 136),
          m,
        );
      case TilikExpression.hint:
      case TilikExpression.proud:
      case TilikExpression.encouraging:
      case TilikExpression.idle:
        canvas.drawPath(
          Path()
            ..moveTo(128, 134)
            ..quadraticBezierTo(150, 150, 174, 134),
          m,
        );
    }
  }

  void _openMouth(Canvas canvas, {required bool big}) {
    final h = big ? 22.0 : 17.0;
    final mouth =
        Path()
          ..moveTo(128, 132)
          ..quadraticBezierTo(150, 136, 176, 130)
          ..quadraticBezierTo(166, 132 + h, 150, 132 + h)
          ..quadraticBezierTo(134, 132 + h, 128, 132)
          ..close();
    canvas.drawPath(mouth, _fill(C.ink));
    canvas.save();
    canvas.clipPath(mouth);
    canvas.drawOval(Rect.fromCenter(center: Offset(150, 132 + h), width: 28, height: h), _fill(_tongue));
    canvas.restore();
    canvas.drawPath(mouth, _ink);
  }

  void _drawEyes(Canvas canvas) {
    final near = const Offset(92, 80);
    final far = const Offset(130, 70);
    switch (expression) {
      case TilikExpression.happy:
      case TilikExpression.celebrating:
      case TilikExpression.proud:
        _happyEye(canvas, near);
        _happyEye(canvas, far, scale: 0.88);
      case TilikExpression.legitimate:
      case TilikExpression.encouraging:
        _openEye(canvas, near, look: const Offset(2, 0));
        _openEye(canvas, far, scale: 0.88, look: const Offset(2, 0));
      case TilikExpression.hint:
        _openEye(canvas, near, look: const Offset(2, 0));
        _happyEye(canvas, far, scale: 0.88);
      case TilikExpression.surprised:
        _wideEye(canvas, near);
        _wideEye(canvas, far, scale: 0.88);
      case TilikExpression.suspicious:
        _openEye(canvas, near, lid: 0.45, look: const Offset(3, 1));
        _openEye(canvas, far, scale: 0.88, lid: 0.45, look: const Offset(3, 1));
      case TilikExpression.warning:
        _openEye(canvas, near, lid: 0.3, look: const Offset(3, 0));
        _openEye(canvas, far, scale: 0.88, lid: 0.3, look: const Offset(3, 0));
      case TilikExpression.thinking:
        _openEye(canvas, near, look: const Offset(-1, -5));
        _openEye(canvas, far, scale: 0.88, look: const Offset(-1, -5));
      case TilikExpression.foundClue:
        _openEye(canvas, near, look: const Offset(3, 2));
        _openEye(canvas, far, scale: 0.88, look: const Offset(3, 2));
      case TilikExpression.idle:
        _openEye(canvas, near, look: const Offset(2, 0));
        _openEye(canvas, far, scale: 0.88, look: const Offset(2, 0));
    }
    _drawBrows(canvas, near, far);
  }

  void _openEye(Canvas canvas, Offset c, {double scale = 1, double lid = 0, Offset look = Offset.zero}) {
    final rx = 12.5 * scale;
    final ry = 14 * scale;
    final eye = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
    canvas.drawOval(eye, _fill(Colors.white));
    canvas.save();
    canvas.clipRect(eye.inflate(2));
    canvas.drawCircle(c + look * scale, 7 * scale, _fill(_pupil));
    canvas.drawCircle(c + look * scale + Offset(2.4, -2.6) * scale, 2.3 * scale, _fill(Colors.white));
    if (lid > 0) {
      // Upper lid lowered: a calm, focused look.
      canvas.drawRect(Rect.fromLTRB(eye.left - 3, eye.top - 3, eye.right + 3, eye.top + ry * 2 * lid), _fill(_fur));
    }
    canvas.restore();
    canvas.drawOval(eye, _ink);
    if (lid > 0) {
      canvas.drawLine(Offset(eye.left, eye.top + ry * 2 * lid), Offset(eye.right, eye.top + ry * 2 * lid), _ink);
    }
  }

  void _wideEye(Canvas canvas, Offset c, {double scale = 1}) {
    final eye = Rect.fromCenter(center: c, width: 29 * scale, height: 33 * scale);
    canvas.drawOval(eye, _fill(Colors.white));
    canvas.drawCircle(c + const Offset(1, 0), 4.6 * scale, _fill(_pupil));
    canvas.drawOval(eye, _ink);
  }

  void _happyEye(Canvas canvas, Offset c, {double scale = 1}) {
    final w = 13 * scale;
    final p =
        Path()
          ..moveTo(c.dx - w, c.dy + 5 * scale)
          ..quadraticBezierTo(c.dx, c.dy - 17 * scale, c.dx + w, c.dy + 5 * scale);
    canvas.drawPath(p, _ink..strokeWidth = _line * 1.5);
  }

  /// Cream brow marks: the head is dark, so brows have to be light to read.
  void _drawBrows(Canvas canvas, Offset near, Offset far) {
    final paint =
        Paint()
          ..color = const Color(0xFFF4F1E8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line * 1.1
          ..strokeCap = StrokeCap.round;
    double nearTilt;
    double farTilt;
    var lift = 0.0;
    switch (expression) {
      case TilikExpression.suspicious:
      case TilikExpression.warning:
        nearTilt = 6;
        farTilt = -6;
      case TilikExpression.encouraging:
        nearTilt = -5;
        farTilt = 5;
        lift = -1;
      case TilikExpression.surprised:
        nearTilt = 0;
        farTilt = 0;
        lift = -9;
      case TilikExpression.thinking:
        nearTilt = 0;
        farTilt = -6;
        lift = -4;
      case TilikExpression.happy:
      case TilikExpression.celebrating:
      case TilikExpression.proud:
        return;
      default:
        nearTilt = 0;
        farTilt = 0;
    }
    final ny = near.dy - 25 + lift;
    final fy = far.dy - 24 + lift;
    canvas.drawLine(Offset(near.dx - 9, ny - nearTilt / 2), Offset(near.dx + 9, ny + nearTilt / 2), paint);
    canvas.drawLine(Offset(far.dx - 8, fy - farTilt / 2), Offset(far.dx + 8, fy + farTilt / 2), paint);
  }

  // ---- Arms and props -----------------------------------------------------------

  static const _shoulderNear = Offset(68, 190);
  static const _shoulderFar = Offset(172, 190);

  void _drawArms(Canvas canvas) {
    switch (expression) {
      case TilikExpression.idle:
        _arm(canvas, _shoulderNear, const Offset(50, 218), const Offset(48, 244));
        _arm(canvas, _shoulderFar, const Offset(192, 214), const Offset(198, 240));
        _magnifier(canvas, const Offset(204, 236), 0.5, 22, 0.9);
      case TilikExpression.happy:
        _arm(canvas, _shoulderNear, const Offset(40, 176), const Offset(44, 146));
        _arm(canvas, _shoulderFar, const Offset(194, 214), const Offset(198, 240));
      case TilikExpression.thinking:
        _arm(canvas, _shoulderNear, const Offset(56, 224), const Offset(100, 238));
        _arm(canvas, _shoulderFar, const Offset(190, 190), const Offset(158, 164));
      case TilikExpression.suspicious:
        _arm(canvas, _shoulderNear, const Offset(30, 180), const Offset(58, 138));
        _arm(canvas, _shoulderFar, const Offset(194, 214), const Offset(198, 240));
        _magnifier(canvas, const Offset(94, 74), 0.55, 24, 1.0);
      case TilikExpression.surprised:
        _arm(canvas, _shoulderNear, const Offset(34, 190), const Offset(34, 156));
        _arm(canvas, _shoulderFar, const Offset(206, 190), const Offset(206, 156));
      case TilikExpression.warning:
        _arm(canvas, _shoulderNear, const Offset(50, 218), const Offset(48, 244));
        _arm(canvas, _shoulderFar, const Offset(206, 176), const Offset(214, 130));
      case TilikExpression.foundClue:
        _arm(canvas, _shoulderNear, const Offset(32, 196), const Offset(18, 168));
        _arm(canvas, _shoulderFar, const Offset(206, 196), const Offset(204, 164));
        _magnifier(canvas, const Offset(208, 138), 0.5, 24, 1.0);
      case TilikExpression.hint:
        _arm(canvas, _shoulderNear, const Offset(44, 170), const Offset(34, 132));
        _arm(canvas, _shoulderFar, const Offset(204, 194), const Offset(206, 166));
        _magnifier(canvas, const Offset(212, 140), 0.5, 24, 1.0);
      case TilikExpression.encouraging:
        _arm(canvas, _shoulderNear, const Offset(60, 222), const Offset(98, 214));
        _arm(canvas, _shoulderFar, const Offset(204, 186), const Offset(212, 150));
      case TilikExpression.celebrating:
        _arm(canvas, _shoulderNear, const Offset(30, 156), const Offset(26, 112));
        _arm(canvas, _shoulderFar, const Offset(210, 152), const Offset(214, 106));
      case TilikExpression.proud:
        _arm(canvas, _shoulderNear, const Offset(30, 224), const Offset(62, 252));
        _arm(canvas, _shoulderFar, const Offset(210, 222), const Offset(176, 252));
      case TilikExpression.legitimate:
        _arm(canvas, _shoulderNear, const Offset(50, 218), const Offset(48, 244));
        _arm(canvas, _shoulderFar, const Offset(204, 184), const Offset(214, 150));
    }
  }

  void _arm(Canvas canvas, Offset shoulder, Offset elbow, Offset hand) {
    _limb(canvas, [shoulder, elbow, hand]);
    _hoof(canvas, hand);
  }

  void _magnifier(Canvas canvas, Offset center, double angle, double r, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    final handle = RRect.fromRectAndRadius(Rect.fromLTWH(-5, r - 2, 11, 38), const Radius.circular(5));
    canvas.drawRRect(handle, _fill(C.accent));
    canvas.drawRRect(handle, _ink);
    canvas.drawCircle(Offset.zero, r, _fill(C.sky));
    canvas.drawCircle(Offset.zero, r, _ink..strokeWidth = _line * 2.4);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = C.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = _line * 1.2,
    );
    // A glint on the glass.
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.62),
      3.5,
      1.2,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = _line * 0.9
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _drawProps(Canvas canvas) {
    switch (expression) {
      case TilikExpression.thinking:
        _questionMark(canvas, const Offset(196, 36));
      case TilikExpression.surprised:
        _exclaim(canvas, const Offset(190, 30));
        _exclaim(canvas, const Offset(212, 48), small: true);
      case TilikExpression.warning:
        _warningSign(canvas, const Offset(40, 70));
      case TilikExpression.foundClue:
        _sparkle(canvas, const Offset(30, 96), 15);
        _sparkle(canvas, const Offset(206, 80), 11);
      case TilikExpression.hint:
        _bulb(canvas, const Offset(196, 40));
      case TilikExpression.happy:
        _sparkle(canvas, const Offset(32, 104), 12);
      case TilikExpression.celebrating:
        _confetti(canvas);
      case TilikExpression.proud:
        _star(canvas, const Offset(198, 56), 17);
        _sparkle(canvas, const Offset(36, 90), 11);
      case TilikExpression.legitimate:
        _checkBadge(canvas, const Offset(40, 76));
      case TilikExpression.encouraging:
        _heart(canvas, const Offset(40, 76));
      case TilikExpression.suspicious:
      case TilikExpression.idle:
        break;
    }
  }

  /// Glyphs are drawn as an ink stroke with a yellow stroke on top, so they
  /// keep the comic outline without needing a font.
  void _glyph(Canvas canvas, Path path, {Color color = C.accent, double width = 7}) {
    final base =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      path,
      base
        ..color = C.ink
        ..strokeWidth = width + _line * 1.6,
    );
    canvas.drawPath(
      path,
      base
        ..color = color
        ..strokeWidth = width,
    );
  }

  void _questionMark(Canvas canvas, Offset o) {
    final p =
        Path()
          ..moveTo(o.dx - 12, o.dy - 6)
          ..cubicTo(o.dx - 12, o.dy - 26, o.dx + 14, o.dy - 26, o.dx + 12, o.dy - 6)
          ..cubicTo(o.dx + 11, o.dy + 4, o.dx, o.dy + 4, o.dx, o.dy + 16);
    _glyph(canvas, p);
    _glyph(
      canvas,
      Path()
        ..moveTo(o.dx, o.dy + 30)
        ..lineTo(o.dx, o.dy + 31),
    );
  }

  void _exclaim(Canvas canvas, Offset o, {bool small = false}) {
    final k = small ? 0.75 : 1.0;
    _glyph(
      canvas,
      Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo(o.dx, o.dy + 22 * k),
      width: 7 * k,
    );
    _glyph(
      canvas,
      Path()
        ..moveTo(o.dx, o.dy + 34 * k)
        ..lineTo(o.dx, o.dy + 35 * k),
      width: 7.5 * k,
    );
  }

  void _warningSign(Canvas canvas, Offset o) {
    final tri =
        Path()
          ..moveTo(o.dx, o.dy - 24)
          ..lineTo(o.dx + 26, o.dy + 20)
          ..lineTo(o.dx - 26, o.dy + 20)
          ..close();
    _shape(canvas, tri, C.accent);
    canvas.drawPath(tri, _ink..strokeWidth = _line * 1.3);
    canvas.drawLine(Offset(o.dx, o.dy - 9), Offset(o.dx, o.dy + 4), _ink..strokeWidth = _line * 1.4);
    canvas.drawCircle(Offset(o.dx, o.dy + 12), 2.4, _fill(C.ink));
  }

  void _sparkle(Canvas canvas, Offset o, double r) {
    final p =
        Path()
          ..moveTo(o.dx, o.dy - r)
          ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
          ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
          ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
          ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
          ..close();
    _shape(canvas, p, C.accent);
  }

  void _star(Canvas canvas, Offset o, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(o.dx + rad * math.cos(a), o.dy + rad * math.sin(a));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    _shape(canvas, p, C.accent);
  }

  void _bulb(Canvas canvas, Offset o) {
    canvas.drawCircle(o, 17, _fill(C.accent));
    canvas.drawCircle(o, 17, _ink);
    final base = RRect.fromRectAndRadius(
      Rect.fromCenter(center: o + const Offset(0, 22), width: 16, height: 11),
      const Radius.circular(3),
    );
    canvas.drawRRect(base, _fill(C.sky));
    canvas.drawRRect(base, _ink);
    final rays =
        Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = _line * 0.8
          ..strokeCap = StrokeCap.round;
    for (final a in [-2.4, -1.57, -0.74]) {
      canvas.drawLine(o + Offset(math.cos(a), math.sin(a)) * 24, o + Offset(math.cos(a), math.sin(a)) * 33, rays);
    }
  }

  /// A check mark in a green badge: the meaning is the shape, not the colour.
  void _checkBadge(Canvas canvas, Offset o) {
    canvas.drawCircle(o, 22, _fill(C.successFill));
    canvas.drawCircle(o, 22, _ink);
    final tick =
        Path()
          ..moveTo(o.dx - 10, o.dy + 1)
          ..lineTo(o.dx - 3, o.dy + 9)
          ..lineTo(o.dx + 11, o.dy - 8);
    canvas.drawPath(
      tick,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _heart(Canvas canvas, Offset o) {
    final p =
        Path()
          ..moveTo(o.dx, o.dy + 14)
          ..cubicTo(o.dx - 26, o.dy - 2, o.dx - 12, o.dy - 22, o.dx, o.dy - 8)
          ..cubicTo(o.dx + 12, o.dy - 22, o.dx + 26, o.dy - 2, o.dx, o.dy + 14)
          ..close();
    _shape(canvas, p, C.accent);
  }

  void _confetti(Canvas canvas) {
    const bits = [
      (Offset(44, 44), 0.5, C.accent),
      (Offset(196, 40), -0.4, C.sky),
      (Offset(70, 12), 0.2, C.accent),
      (Offset(172, 10), 0.9, C.ink),
      (Offset(22, 78), -0.6, C.sky),
      (Offset(220, 78), 0.3, C.accent),
    ];
    for (final b in bits) {
      canvas.save();
      canvas.translate(b.$1.dx, b.$1.dy);
      canvas.rotate(b.$2);
      final r = Rect.fromCenter(center: Offset.zero, width: 14, height: 7);
      canvas.drawRect(r, _fill(b.$3));
      if (b.$3 != C.ink) canvas.drawRect(r, _ink..strokeWidth = _line * 0.7);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(TilikPainter old) => old.expression != expression || old.bust != bust;
}
