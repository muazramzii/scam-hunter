import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/tokens.dart';
import 'story_scene.dart';

/// The picture in a comic panel. Drawn from shapes and icons, in the same ink
/// outline and flat colours as the rest of the app, so it needs no image files.
class PanelArtView extends StatelessWidget {
  const PanelArtView(this.art, {super.key, this.height = 176});

  final PanelArt art;
  final double height;

  Color get _background => switch (art) {
    PanelArt.sms || PanelArt.call || PanelArt.group || PanelArt.portal => C.sky,
    PanelArt.chat || PanelArt.email || PanelArt.shop || PanelArt.bank => C.accentSoft,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(R.l),
        border: Border.all(color: C.ink, width: Stroke.heavy),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(R.l - 2),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Emphasis lines: the comic way of saying "look here".
            Positioned.fill(child: CustomPaint(painter: _BurstPainter())),
            Padding(padding: const EdgeInsets.all(8), child: FittedBox(fit: BoxFit.scaleDown, child: _subject())),
          ],
        ),
      ),
    );
  }

  Widget _subject() => switch (art) {
    PanelArt.sms => const _Phone(lines: [_Bubble(width: 62, lines: 3, link: true)], badge: true),
    PanelArt.chat => const _Phone(
      lines: [_Bubble(width: 58, lines: 2), _Bubble(width: 50, lines: 1, mine: true), _Bubble(width: 62, lines: 2)],
    ),
    PanelArt.email => const _Sticker(Icons.mail_outline_rounded, extra: Icons.alternate_email_rounded),
    PanelArt.shop => const _Sticker(Icons.shopping_bag_outlined, extra: Icons.sell_outlined),
    PanelArt.bank => const _Sticker(Icons.account_balance_outlined, extra: Icons.credit_card_rounded),
    PanelArt.call => const _Sticker(Icons.phone_in_talk_outlined, extra: Icons.help_outline_rounded),
    PanelArt.group => const _Sticker(Icons.groups_outlined, extra: Icons.trending_up_rounded),
    PanelArt.portal => const _Sticker(Icons.web_asset_outlined, extra: Icons.checklist_rounded),
  };
}

class _BurstPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final paint =
        Paint()
          ..color = C.ink
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
    final r = math.min(size.width, size.height) * 0.5;
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final inner = r * (i.isEven ? 0.92 : 0.98);
      final outer = r * (i.isEven ? 1.12 : 1.06);
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * inner,
        c + Offset(math.cos(a), math.sin(a)) * outer,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => false;
}

class _Sticker extends StatelessWidget {
  const _Sticker(this.icon, {required this.extra});
  final IconData icon;
  final IconData extra;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              color: C.accent,
              shape: BoxShape.circle,
              border: Border.all(color: C.ink, width: Stroke.heavy),
              boxShadow: const [BoxShadow(color: C.ink, offset: Stroke.shadow)],
            ),
            child: Icon(icon, size: 58, color: C.ink),
          ),
          Positioned(
            right: 0,
            top: 6,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: C.surface,
                shape: BoxShape.circle,
                border: Border.all(color: C.ink, width: Stroke.line),
              ),
              child: Icon(extra, size: 24, color: C.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.lines, this.badge = false});
  final List<Widget> lines;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 152,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 100,
            height: 152,
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
            decoration: BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.ink, width: Stroke.heavy),
              boxShadow: const [BoxShadow(color: C.ink, offset: Stroke.shadow)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in lines) ...[l, const SizedBox(height: 6)],
              ],
            ),
          ),
          Positioned(
            top: 4,
            left: 36,
            child: Container(
              width: 28,
              height: 4,
              decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          if (badge)
            Positioned(
              right: -2,
              top: -10,
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: C.ink, width: Stroke.line),
                ),
                child: const Text(
                  '1',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: C.ink, height: 1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.width, required this.lines, this.mine = false, this.link = false});
  final double width;
  final int lines;
  final bool mine;
  final bool link;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: mine ? C.accent : C.sunken,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: C.ink, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines; i++)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2.5),
                height: 3,
                width: link && i == lines - 1 ? width * 0.6 : double.infinity,
                color: link && i == lines - 1 ? C.ink : C.inkTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
