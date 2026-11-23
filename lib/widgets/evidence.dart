import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../logic/investigation.dart';
import '../models/case_model.dart';
import '../ui/components.dart';
import '../ui/motion.dart';
import '../ui/tokens.dart';

/// Gives evidence widgets access to the attempt in progress and the tap handler.
class InvestigationScope extends InheritedNotifier<InvestigationController> {
  const InvestigationScope({
    super.key,
    required InvestigationController controller,
    required this.lang,
    required this.onSegTap,
    required super.child,
  }) : super(notifier: controller);

  final Lang lang;
  final void Function(Seg seg) onSegTap;

  static InvestigationScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InvestigationScope>()!;

  InvestigationController get controller => notifier!;
}

// Colours inside evidence. Evidence sits on light surfaces only.
const _link = Color(0xFF1F5FB5);

/// Inline evidence text made of tappable segments. A found clue gets a soft
/// highlight that fades in, followed by its numbered pin. Checked normal parts
/// are dimmed with a dotted underline.
class SegText extends StatefulWidget {
  const SegText(this.segs, {super.key, this.style, this.textAlign = TextAlign.start, this.onDark = false});

  final List<Seg> segs;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool onDark;

  @override
  State<SegText> createState() => _SegTextState();
}

class _SegTextState extends State<SegText> with SingleTickerProviderStateMixin {
  final Map<int, TapGestureRecognizer> _recognizers = {};
  late final AnimationController _flash = AnimationController(vsync: this, duration: Motion.slow, value: 1);
  int _seenStamp = -1;

  TapGestureRecognizer _recognizer(Seg seg, void Function(Seg) onTap) =>
      _recognizers.putIfAbsent(seg.uid, () => TapGestureRecognizer())..onTap = () => onTap(seg);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = InvestigationScope.of(context).controller;
    final e = c.event;
    if (e is FoundEvent && e.stamp != _seenStamp) {
      _seenStamp = e.stamp;
      final mine = widget.segs.any((s) => s.clue == e.clue.id);
      if (mine && !MediaQuery.of(context).disableAnimations) _flash.forward(from: 0);
    }
  }

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = InvestigationScope.of(context);
    final c = scope.controller;
    final base = DefaultTextStyle.of(context).style.merge(widget.style);
    return AnimatedBuilder(
      animation: _flash,
      builder: (context, _) {
        final spans = <InlineSpan>[];
        for (var i = 0; i < widget.segs.length; i++) {
          final seg = widget.segs[i];
          spans.add(
            TextSpan(
              text: seg.text.of(scope.lang),
              recognizer: _recognizer(seg, scope.onSegTap),
              style: _styleFor(seg, c),
            ),
          );
          // The pin goes after the last segment of a found clue.
          final clueId = seg.clue;
          final lastOfClue = clueId != null && (i == widget.segs.length - 1 || widget.segs[i + 1].clue != clueId);
          if (clueId != null && lastOfClue && c.isFound(clueId)) {
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(left: 3, right: 4),
                  child: EvidencePin(
                    number: c.numberOf(clueId),
                    kind: c.scamCase.clue(clueId).kind,
                    size: 18,
                    animate: c.latestClueId == clueId,
                  ),
                ),
              ),
            );
          }
        }
        return Text.rich(TextSpan(style: base, children: spans), textAlign: widget.textAlign);
      },
    );
  }

  TextStyle? _styleFor(Seg seg, InvestigationController c) {
    final clueId = seg.clue;
    final linkStyle =
        seg.isLink && !widget.onDark
            ? const TextStyle(color: _link, decoration: TextDecoration.underline, decorationColor: _link)
            : null;
    if (clueId != null && c.isFound(clueId)) {
      final kind = c.scamCase.clue(clueId).kind;
      final t = c.latestClueId == clueId ? _flash.value : 1.0;
      // Discovery: the highlight swells to a stronger glow, then settles to its
      // resting tint. One pulse, never repeated.
      final settled = Color.lerp(Colors.transparent, markTint(kind), (t * 2).clamp(0.0, 1.0))!;
      final glow = markColor(kind).withValues(alpha: 0.36);
      return (linkStyle ?? const TextStyle()).copyWith(
        backgroundColor: Color.lerp(settled, glow, math.sin(math.pi * t) * 0.75),
      );
    }
    if (clueId != null && c.hintClueId == clueId) {
      return (linkStyle ?? const TextStyle()).copyWith(
        backgroundColor: C.warningMark,
        decoration: TextDecoration.underline,
        decorationStyle: TextDecorationStyle.dashed,
        decorationColor: C.warning,
      );
    }
    if (c.isCheckedDecoy(seg)) {
      return TextStyle(
        color: widget.onDark ? Colors.white70 : C.inkSecondary,
        decoration: TextDecoration.underline,
        decorationStyle: TextDecorationStyle.dotted,
        decorationColor: widget.onDark ? Colors.white54 : C.inkTertiary,
      );
    }
    return linkStyle;
  }
}

/// A button inside the evidence (e.g. "Verify account"). The whole button is
/// one segment.
class _SegButton extends StatelessWidget {
  const _SegButton(this.seg);
  final Seg seg;

  @override
  Widget build(BuildContext context) {
    final scope = InvestigationScope.of(context);
    final c = scope.controller;
    final found = seg.clue != null && c.isFound(seg.clue!);
    final checked = c.isCheckedDecoy(seg);
    final kind = found ? c.scamCase.clue(seg.clue!).kind : null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Material(
          color: checked ? const Color(0xFF8C939E) : const Color(0xFF1F5FB5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: BorderSide(color: kind == null ? Colors.transparent : markColor(kind), width: 3),
          ),
          child: InkWell(
            onTap: () => scope.onSegTap(seg),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
              child: Text(
                seg.text.of(scope.lang),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
        if (found) ...[
          const SizedBox(width: Sp.s),
          EvidencePin(number: c.numberOf(seg.clue!), kind: kind!, animate: c.latestClueId == seg.clue),
        ],
      ],
    );
  }
}

/// Renders one content block of an email or web page.
class BlockView extends StatelessWidget {
  const BlockView(this.block, {super.key});

  final Block block;

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case BlockType.heading:
        return SegText(block.segs, style: T.headline.copyWith(fontSize: 19, fontWeight: FontWeight.w800));
      case BlockType.text:
        return SegText(block.segs, style: T.body.copyWith(fontSize: 16));
      case BlockType.small:
        return SegText(block.segs, style: T.footnote);
      case BlockType.button:
        return _SegButton(block.segs.first);
      case BlockType.quote:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: C.ground, borderRadius: BorderRadius.circular(R.s)),
          child: SegText(block.segs, style: T.callout.copyWith(color: C.ink, fontStyle: FontStyle.italic)),
        );
      case BlockType.banner:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(color: const Color(0xFF9F1D1D), borderRadius: BorderRadius.circular(4)),
          child: SegText(
            block.segs,
            onDark: true,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        );
    }
  }
}

/// Page content settles in top to bottom the first time it is shown.
List<Widget> _blocks(List<Block> blocks, {required bool animateIn}) => [
  for (final (i, b) in blocks.indexed) ...[
    Reveal(
      enabled: animateIn,
      delay: Duration(milliseconds: 120 + math.min(i * 45, 360)),
      offset: const Offset(0, 8),
      child: BlockView(b),
    ),
    const SizedBox(height: 14),
  ],
];

class ArtifactView extends StatelessWidget {
  const ArtifactView(this.artifact, {super.key, this.animateIn = false});
  final Artifact artifact;

  /// Play the arrival (messages one by one, page content settling in).
  /// True only the first time the player opens this piece of evidence.
  final bool animateIn;

  @override
  Widget build(BuildContext context) {
    return switch (artifact) {
      final ChatArtifact a => _ChatView(a, animateIn: animateIn),
      final EmailArtifact a => _EmailView(a, animateIn: animateIn),
      final WebArtifact a => _WebView(a, animateIn: animateIn),
    };
  }
}

// ---------------------------------------------------------------------------
// Chat (SMS or messenger)
// ---------------------------------------------------------------------------

class _ChatView extends StatelessWidget {
  const _ChatView(this.a, {required this.animateIn});
  final ChatArtifact a;
  final bool animateIn;

  @override
  Widget build(BuildContext context) {
    final lang = InvestigationScope.of(context).lang;
    final sms = a.style == ChatStyle.sms;
    final contactText = a.contact.text.of(lang).trim();
    final initial = RegExp(r'^[A-Za-z]').hasMatch(contactText) ? contactText[0].toUpperCase() : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Conversation header
        Container(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, Sp.m),
          decoration: const BoxDecoration(color: C.surface, border: Border(bottom: Stroke.border)),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.sky,
                  shape: BoxShape.circle,
                  border: Border.all(color: C.ink, width: Stroke.line),
                ),
                child:
                    initial == null
                        ? const Icon(Icons.person_rounded, color: C.ink, size: 22)
                        : Text(initial, style: T.title2.copyWith(fontSize: 18)),
              ),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegText([a.contact], style: T.headline),
                    if (a.contactSub != null) SegText([a.contactSub!], style: T.footnote),
                  ],
                ),
              ),
              Icon(
                switch (a.style) {
                  ChatStyle.sms => Icons.sms_outlined,
                  ChatStyle.messenger => Icons.chat_bubble_outline_rounded,
                  ChatStyle.call => Icons.phone_in_talk_outlined,
                },
                color: C.ink,
                size: 22,
              ),
            ],
          ),
        ),
        // Thread
        Container(
          // SMS sits on plain paper; a chat app or call transcript on newsprint,
          // so the kinds read apart.
          color: sms ? C.ground : C.chatThread,
          padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (a.dayLabel != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: Sp.m),
                  child: Text(a.dayLabel!.of(lang), textAlign: TextAlign.center, style: T.caption),
                ),
              // Messages arrive one after another, like a conversation, each
              // sliding in from its own side.
              for (final (i, m) in a.messages.indexed)
                Reveal(
                  enabled: animateIn,
                  delay: Duration(milliseconds: 150 + i * 280),
                  offset: Offset(m.incoming ? -14 : 14, 6),
                  child: _Bubble(
                    message: m,
                    incomingColor: sms ? C.smsIncoming : C.surface,
                    // Consecutive messages from the same side sit closer together.
                    tight: i + 1 < a.messages.length && a.messages[i + 1].incoming == m.incoming,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.incomingColor, required this.tight});
  final ChatMessage message;
  final Color incomingColor;
  final bool tight;

  @override
  Widget build(BuildContext context) {
    final lang = InvestigationScope.of(context).lang;
    final m = message;
    final maxW = MediaQuery.sizeOf(context).width * 0.8;
    final fill = m.incoming ? incomingColor : C.outgoing;
    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(R.bubble),
        border: Border.all(color: C.ink, width: Stroke.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child:
                m.incoming
                    ? SegText(m.segs, style: T.body.copyWith(fontSize: 16.5, height: 1.42))
                    : Text(
                      m.segs.map((s) => s.text.of(lang)).join(),
                      style: T.body.copyWith(fontSize: 16.5, height: 1.42),
                    ),
          ),
          if (m.time.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(m.time, style: T.caption.copyWith(fontSize: 11, fontFeatures: T.tabular)),
          ],
        ],
      ),
    );
    return Align(
      alignment: m.incoming ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Padding(
          // The last bubble of a run carries a speech tail, so it needs room below.
          padding: EdgeInsets.only(bottom: tight ? 6 : Sp.l + 4),
          child:
              tight
                  ? bubble
                  : Stack(
                    clipBehavior: Clip.none,
                    children: [
                      bubble,
                      Positioned(
                        bottom: -9,
                        left: m.incoming ? 18 : null,
                        right: m.incoming ? null : 18,
                        width: 16,
                        height: 11,
                        child: CustomPaint(painter: _TailPainter(fill: fill, pointsLeft: m.incoming)),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}

/// A comic speech-bubble tail. Its fill covers the bubble's bottom outline
/// where they join, and its two outer edges are inked.
class _TailPainter extends CustomPainter {
  _TailPainter({required this.fill, required this.pointsLeft});
  final Color fill;
  final bool pointsLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = Offset(1, 0);
    final b = Offset(w - 1, 0);
    final tip = pointsLeft ? Offset(2, h) : Offset(w - 2, h);
    canvas.drawPath(Path()..addPolygon([a, b, tip], true), Paint()..color = fill);
    final edge =
        Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = Stroke.line
          ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()..addPolygon(pointsLeft ? [a, tip, b] : [b, tip, a], false), edge);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.fill != fill || old.pointsLeft != pointsLeft;
}

// ---------------------------------------------------------------------------
// Email
// ---------------------------------------------------------------------------

class _EmailView extends StatelessWidget {
  const _EmailView(this.a, {required this.animateIn});
  final EmailArtifact a;
  final bool animateIn;

  @override
  Widget build(BuildContext context) {
    final lang = InvestigationScope.of(context).lang;
    return Container(
      color: C.surface,
      padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Simulated apps keep plain, real-world type; the poster voice is the game's, not the evidence's.
          SegText(a.subject, style: T.headline.copyWith(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: Sp.l),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: C.sky,
                  shape: BoxShape.circle,
                  border: Border.all(color: C.ink, width: Stroke.line),
                ),
                child: const Icon(Icons.account_balance_outlined, size: 18, color: C.ink),
              ),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegText([a.fromName], style: T.subhead.copyWith(fontWeight: FontWeight.w600)),
                    SegText([a.fromAddress], style: T.footnote),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        style: T.footnote,
                        children: [
                          TextSpan(text: lang == Lang.ms ? 'Kepada: ' : 'To: '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            child: SegText([a.to], style: T.footnote),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (a.time.isNotEmpty) Text(a.time, style: T.footnote.copyWith(fontFeatures: T.tabular)),
            ],
          ),
          const SizedBox(height: Sp.l),
          const Divider(),
          const SizedBox(height: Sp.l),
          ..._blocks(a.body, animateIn: animateIn),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Web page or app screen
// ---------------------------------------------------------------------------

class _WebView extends StatelessWidget {
  const _WebView(this.a, {required this.animateIn});
  final WebArtifact a;
  final bool animateIn;

  @override
  Widget build(BuildContext context) {
    final lang = InvestigationScope.of(context).lang;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (a.isApp)
          Container(
            color: const Color(0xFF0F5A4C),
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter, vertical: Sp.l),
            child: Row(
              children: [
                const Icon(Icons.account_balance_outlined, color: Colors.white, size: 22),
                const SizedBox(width: Sp.m),
                Text(a.siteName.of(lang), style: T.headline.copyWith(color: Colors.white)),
              ],
            ),
          )
        else ...[
          // Browser address bar
          Container(
            color: C.sunken,
            padding: const EdgeInsets.fromLTRB(Sp.m, Sp.s, Sp.m, Sp.s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 10),
              decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(R.m),
                border: Border.all(color: C.ink, width: Stroke.line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.public_rounded, size: 16, color: C.ink),
                  const SizedBox(width: Sp.s),
                  Expanded(child: SegText([a.url], style: T.subhead.copyWith(fontWeight: FontWeight.w400))),
                ],
              ),
            ),
          ),
          Container(
            color: const Color(0xFF16181D),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              a.siteName.of(lang),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: Color(0xFFFFD84D),
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                fontSize: 13,
              ),
            ),
          ),
        ],
        Container(
          color: C.surface,
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.xl, Sp.gutter, Sp.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _blocks(a.body, animateIn: animateIn),
          ),
        ),
      ],
    );
  }
}
