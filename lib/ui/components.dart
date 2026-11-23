import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/case_model.dart';
import 'tokens.dart';

// ---------------------------------------------------------------------------
// Panels and presses
// ---------------------------------------------------------------------------

/// A comic panel: white (or tinted) paper with an ink outline. Only the one
/// featured panel on a screen gets the hard offset shadow.
class InkPanel extends StatelessWidget {
  const InkPanel({
    super.key,
    required this.child,
    this.color = C.surface,
    this.padding = const EdgeInsets.all(Sp.l),
    this.radius = R.l,
    this.shadow = false,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: C.ink, width: Stroke.line),
        boxShadow: shadow ? const [BoxShadow(color: C.ink, offset: Stroke.shadowLarge)] : null,
      ),
      child: child,
    );
  }
}

/// Scales its child down slightly while pressed. Purely visual; the child
/// keeps its own semantics and tap handling.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.enabled = true});
  final Widget child;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (widget.enabled && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.975 : 1,
        duration: Motion.fast,
        curve: Motion.standard,
        child: widget.child,
      ),
    );
  }
}

/// Something you press "into the page": it carries a hard ink shadow, and on
/// press it moves onto that shadow, like a printed button being pushed.
class _InkPress extends StatefulWidget {
  const _InkPress({required this.child, required this.enabled, required this.radius});
  final Widget child;
  final bool enabled;
  final double radius;

  @override
  State<_InkPress> createState() => _InkPressState();
}

class _InkPressState extends State<_InkPress> {
  bool _down = false;

  void _set(bool v) {
    if (widget.enabled && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final lifted = widget.enabled && !_down;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 90),
        curve: Motion.standard,
        transform: Matrix4.translationValues(lifted ? 0 : Stroke.shadow.dx, lifted ? 0 : Stroke.shadow.dy, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: lifted ? const [BoxShadow(color: C.ink, offset: Stroke.shadow)] : const [],
        ),
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

/// The one primary action on a screen: yellow, inked, full width, 56 tall,
/// with a hard shadow it presses into. [onYellow] is for a button that sits on
/// a yellow panel: solid ink with yellow lettering, so it never disappears.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.onYellow = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool onYellow;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final style = FilledButton.styleFrom(
      backgroundColor: onYellow ? C.ink : C.accent,
      foregroundColor: onYellow ? C.accent : C.ink,
      disabledBackgroundColor: C.sunken,
      disabledForegroundColor: C.inkSecondary,
      minimumSize: const Size.fromHeight(56),
      textStyle: T.button,
      elevation: 0,
      side: BorderSide(color: enabled ? C.ink : C.inkTertiary, width: Stroke.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.button)),
    ).copyWith(overlayColor: WidgetStateProperty.all((onYellow ? C.accent : C.ink).withValues(alpha: 0.08)));
    final button =
        icon == null
            ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
            : FilledButton.icon(
              onPressed: onPressed,
              style: style,
              iconAlignment: IconAlignment.end,
              icon: Icon(icon, size: 22),
              label: Text(label),
            );
    // On a yellow panel an ink shadow would vanish into the ink button; it
    // presses by scale instead.
    if (onYellow) return PressScale(enabled: enabled, child: button);
    return _InkPress(
      enabled: enabled,
      radius: R.button,
      child:
          icon == null
              ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
              : FilledButton.icon(
                onPressed: onPressed,
                style: style,
                iconAlignment: IconAlignment.end,
                icon: Icon(icon, size: 22),
                label: Text(label),
              ),
    );
  }
}

/// A quieter companion action: white paper with an ink outline, no shadow.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = true});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: C.surface,
      foregroundColor: C.ink,
      disabledBackgroundColor: C.sunken,
      disabledForegroundColor: C.inkSecondary,
      minimumSize: expand ? const Size.fromHeight(56) : const Size(56, 56),
      padding: const EdgeInsets.symmetric(horizontal: Sp.l),
      textStyle: T.button.copyWith(fontSize: 16),
      elevation: 0,
      side: BorderSide(color: onPressed == null ? C.inkTertiary : C.ink, width: Stroke.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.button)),
    ).copyWith(overlayColor: WidgetStateProperty.all(C.accentSoft));
    return PressScale(
      enabled: onPressed != null,
      child:
          icon == null
              ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
              : FilledButton.icon(onPressed: onPressed, style: style, icon: Icon(icon, size: 20), label: Text(label)),
    );
  }
}

/// Bottom action area that sits above the system navigation bar.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children, this.showDivider = false});
  final List<Widget> children;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: C.ground, border: showDivider ? const Border(top: Stroke.border) : null),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: Sp.l),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, 0),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page structure
// ---------------------------------------------------------------------------

/// Large page title with optional supporting line.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.title, {super.key, this.subtitle, this.trailing, this.padding});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(Sp.gutter, Sp.m, Sp.gutter, Sp.l),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: T.largeTitle)),
                if (subtitle != null) ...[const SizedBox(height: Sp.s), Text(subtitle!, style: T.callout)],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Heading for a section of content. Sentence case, no label above it.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.trailing, this.padding});
  final String text;
  final Widget? trailing;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(Sp.gutter, Sp.xxl, Sp.gutter, Sp.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: T.title2))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0});
  final double indent;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.only(left: indent), child: const Divider(height: 1));
}

// ---------------------------------------------------------------------------
// Grouped lists (profile, settings, decision options)
// ---------------------------------------------------------------------------

class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, this.header, required this.children, this.footer, this.dividerIndent = Sp.l});
  final String? header;
  final List<Widget> children;
  final String? footer;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(Hairline(indent: dividerIndent));
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) SectionHeading(header!),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.gutter - 4),
          child: DecoratedBox(
            // Painted in front: the white rows fill the box and would hide an outline drawn behind them.
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(R.l),
              border: Border.all(color: C.ink, width: Stroke.line),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(R.l - Stroke.line),
              child: Material(color: C.surface, child: Column(children: rows)),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter + 4, Sp.s, Sp.gutter + 4, 0),
            child: Text(footer!, style: T.footnote),
          ),
      ],
    );
  }
}

class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.showChevron,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final bool? showChevron;

  @override
  Widget build(BuildContext context) {
    final chevron = showChevron ?? (onTap != null && trailing == null);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.l, vertical: 12),
          child: Row(
            children: [
              if (leading != null) ...[SizedBox(width: 28, child: Center(child: leading)), const SizedBox(width: Sp.m)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: T.body.copyWith(color: titleColor ?? C.ink, height: 1.3)),
                    if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: T.footnote)],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: Sp.m), trailing!],
              if (chevron) ...[
                const SizedBox(width: Sp.s),
                const Icon(Icons.chevron_right_rounded, color: C.ink, size: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Trailing value text for a grouped row.
class RowValue extends StatelessWidget {
  const RowValue(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: T.body.copyWith(color: C.ink, fontWeight: FontWeight.w700, fontFeatures: T.tabular));
}

// ---------------------------------------------------------------------------
// Controls
// ---------------------------------------------------------------------------

/// Segmented control: an inked track; the selected segment is solid ink with
/// yellow lettering, and slides between options.
class SegmentedControl<V> extends StatelessWidget {
  const SegmentedControl({super.key, required this.options, required this.value, required this.onChanged});

  final List<(V, String)> options;
  final V value;
  final ValueChanged<V> onChanged;

  @override
  Widget build(BuildContext context) {
    final index = options.indexWhere((o) => o.$1 == value);
    final reduce = MediaQuery.of(context).disableAnimations;
    return Container(
      height: 46,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(R.button),
        border: Border.all(color: C.ink, width: Stroke.line),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: reduce ? Duration.zero : Motion.medium,
                curve: Motion.decelerate,
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(R.s + 2))),
              ),
              Row(
                children: [
                  for (final (v, label) in options)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: v == value,
                        // InkWell, not a bare gesture detector: it is focusable, so keyboard
                        // and Switch Access users can reach and activate each segment.
                        child: InkWell(
                          onTap: () => onChanged(v),
                          borderRadius: BorderRadius.circular(R.s + 2),
                          focusColor: C.accentSoft,
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: reduce ? Duration.zero : Motion.fast,
                              style: T.subhead.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: v == value ? C.accent : C.ink,
                              ),
                              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress
// ---------------------------------------------------------------------------

/// A thick inked progress bar. Fills from empty when it first appears, then
/// animates to each new value.
class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, this.color = C.accent, this.height = 14});
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: C.ink, width: Stroke.line),
      ),
      padding: const EdgeInsets.all(2),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduce ? value.clamp(0, 1) : 0, end: value.clamp(0, 1)),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 650),
        curve: Motion.decelerate,
        builder:
            (context, v, _) => Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
      ),
    );
  }
}

/// A row of inked segments, one per step. Used where the count itself matters.
/// The fill travels across the segments, from empty on first appearance.
class SegmentedProgress extends StatelessWidget {
  const SegmentedProgress({super.key, required this.total, required this.filled, this.color = C.accent});
  final int total;
  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? filled.toDouble() : 0, end: filled.toDouble()),
      duration: reduce ? Duration.zero : Motion.slow,
      curve: Motion.decelerate,
      builder:
          (context, v, _) => Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: C.surface,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: C.ink, width: 1.5),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: (v - i).clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: ColoredBox(color: color),
                    ),
                  ),
                ),
              ],
            ],
          ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small marks
// ---------------------------------------------------------------------------

/// Three ascending inked bars, filled up to the case difficulty.
class DifficultyMeter extends StatelessWidget {
  const DifficultyMeter({super.key, required this.difficulty, required this.label});
  final Difficulty difficulty;
  final String label;

  @override
  Widget build(BuildContext context) {
    final level = difficulty.index + 1;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(
              width: 5,
              height: 7.0 + i * 4,
              decoration: BoxDecoration(
                color: i < level ? C.ink : C.surface,
                border: Border.all(color: C.ink, width: 1.2),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
          const SizedBox(width: 6),
          Text(label, style: T.footnote.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Category icon on a sky tile with an ink outline.
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph(this.icon, {super.key, this.size = 44, this.muted = false});
  final IconData icon;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: muted ? C.sunken : C.sky,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: muted ? C.inkTertiary : C.ink, width: Stroke.line),
      ),
      child: Icon(icon, size: size * 0.5, color: muted ? C.inkTertiary : C.ink),
    );
  }
}

/// Pin colour: the darker red and green, so white numbers stay readable.
Color markColor(ClueKind kind) => kind == ClueKind.redFlag ? C.danger : C.success;
Color markTint(ClueKind kind) => kind == ClueKind.redFlag ? C.dangerMark : C.successMark;

/// Numbered evidence pin. The same number follows a clue from the evidence
/// to the decision and the result.
class EvidencePin extends StatelessWidget {
  const EvidencePin({
    super.key,
    required this.number,
    required this.kind,
    this.size = 20,
    this.animate = false,
    this.missed = false,
  });
  final int number;
  final ClueKind kind;
  final double size;
  final bool animate;

  /// An unfound clue on the result screen: the same pin, a dashed empty ring.
  final bool missed;

  @override
  Widget build(BuildContext context) {
    final glyph = TextStyle(
      fontFamily: 'Archivo',
      fontVariations: const [FontVariation('wght', 900), FontVariation('wdth', 90)],
      fontSize: size * 0.58,
      fontWeight: FontWeight.w900,
      color: missed ? markColor(kind) : Colors.white,
      height: 1,
      fontFeatures: T.tabular,
    );
    final pin =
        missed
            ? CustomPaint(
              painter: _DashedRingPainter(markColor(kind)),
              child: SizedBox.square(dimension: size, child: Center(child: Text('?', style: glyph))),
            )
            : Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: markColor(kind),
                shape: BoxShape.circle,
                border: Border.all(color: C.ink, width: 1.5),
              ),
              child: Text('$number', style: glyph),
            );
    if (!animate || MediaQuery.of(context).disableAnimations) return pin;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: Motion.medium,
      curve: Curves.easeOutBack,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: pin,
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  _DashedRingPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashes = 10;
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
    final rect = (Offset.zero & size).deflate(1);
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}

/// Avatar: an ink glyph on a sky disc. Avatars differ by glyph only.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.icon, this.size = 56, this.locked = false});
  final IconData icon;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: locked ? C.sunken : C.sky,
        border: Border.all(color: locked ? C.inkTertiary : C.ink, width: Stroke.line),
      ),
      child: Icon(icon, size: size * 0.48, color: locked ? C.inkTertiary : C.ink),
    );
  }
}

/// Drawn coin: a yellow disc with an ink rim and inner ring.
class CoinMark extends StatelessWidget {
  const CoinMark({super.key, this.size = 15, this.color = C.ink});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: size, child: CustomPaint(painter: _CoinPainter(color)));
}

class _CoinPainter extends CustomPainter {
  _CoinPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    canvas.drawCircle(c, s * 0.44, Paint()..color = C.accent);
    final p =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.12;
    canvas.drawCircle(c, s * 0.42, p);
    canvas.drawCircle(c, s * 0.18, p..strokeWidth = s * 0.1);
  }

  @override
  bool shouldRepaint(_CoinPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Rubber stamp: the app's identity motif.
// ---------------------------------------------------------------------------

/// A rubber-stamp mark ("SCAM?", "SCAM!", "SAH"): heavy wide capitals inside a
/// double ink rule, tilted, in stamp red or green. With [slam], it lands once:
/// it drops from larger and slightly transparent, overshoots, and settles.
class Stamp extends StatelessWidget {
  const Stamp(
    this.text, {
    super.key,
    this.color = C.dangerFill,
    this.angle = -0.14,
    this.size = 22,
    this.slam = false,
    this.slamDelay = Duration.zero,
    this.onLanded,
  });

  final String text;
  final Color color;
  final double angle;
  final double size;
  final bool slam;
  final Duration slamDelay;

  /// Called once when a slammed stamp hits the page (for sound and haptics).
  final VoidCallback? onLanded;

  @override
  Widget build(BuildContext context) {
    final mark = Transform.rotate(
      angle: angle,
      child: Container(
        padding: EdgeInsets.all(size * 0.12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: color, width: size * 0.13),
          color: C.surface.withValues(alpha: 0.85),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: size * 0.4, vertical: size * 0.18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.16),
            border: Border.all(color: color, width: size * 0.06),
          ),
          child: Text(text, style: T.stamp.copyWith(fontSize: size, color: color)),
        ),
      ),
    );
    if (!slam || MediaQuery.of(context).disableAnimations) {
      if (slam) WidgetsBinding.instance.addPostFrameCallback((_) => onLanded?.call());
      return Semantics(label: text, excludeSemantics: true, child: mark);
    }
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: _Slam(delay: slamDelay, onLanded: onLanded, child: mark),
    );
  }
}

class _Slam extends StatefulWidget {
  const _Slam({required this.child, required this.delay, this.onLanded});
  final Widget child;
  final Duration delay;
  final VoidCallback? onLanded;

  @override
  State<_Slam> createState() => _SlamState();
}

class _SlamState extends State<_Slam> with SingleTickerProviderStateMixin {
  static const _drop = Duration(milliseconds: 520);
  late final AnimationController _c;
  late final Animation<double> _t;
  bool _landed = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + _drop;
    _c = AnimationController(vsync: this, duration: total);
    // The delay lives inside the timeline (no timer), like the other motion helpers.
    final start = widget.delay.inMicroseconds / total.inMicroseconds;
    _t = CurvedAnimation(parent: _c, curve: Interval(start, 1));
    _c
      ..addListener(() {
        // The stamp "lands" when the drop reaches page height.
        if (!_landed && _t.value >= 0.42) {
          _landed = true;
          widget.onLanded?.call();
        }
      })
      ..forward();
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
        final t = _t.value;
        // Drop from 1.8x to 1.0 by 42%, squash to 0.94, settle back to 1.
        final double scale;
        if (t < 0.42) {
          scale = 1.8 - 0.8 * Curves.easeInCubic.transform(t / 0.42);
        } else {
          final k = (t - 0.42) / 0.58;
          scale = 1 - 0.06 * math.sin(k * math.pi) * (1 - k);
        }
        final opacity = (t / 0.3).clamp(0.0, 1.0);
        return Opacity(opacity: opacity, child: Transform.scale(scale: scale, child: child));
      },
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// Brand mark: a lens reading two lines of a message, on a yellow tile.
// ---------------------------------------------------------------------------

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72, this.corner = 0.26});
  final double size;

  /// Corner radius as a fraction of size: 0.26 is the app tile, 0.5 a circle
  /// (the shape Android's own launch screen shows).
  final double corner;

  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: size, child: CustomPaint(painter: _BrandMarkPainter(corner)));
}

class _BrandMarkPainter extends CustomPainter {
  _BrandMarkPainter(this.corner);
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bg = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * corner));
    canvas.drawRRect(bg, Paint()..color = C.accent);
    canvas.drawRRect(
      bg.deflate(s * 0.02),
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.04,
    );

    final stroke =
        Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    final center = Offset(s * 0.45, s * 0.45);
    canvas.drawCircle(center, s * 0.205, Paint()..color = C.surface);
    canvas.drawCircle(center, s * 0.205, stroke..strokeWidth = s * 0.07);
    canvas.drawLine(Offset(s * 0.605, s * 0.605), Offset(s * 0.75, s * 0.75), stroke..strokeWidth = s * 0.095);

    final lines =
        Paint()
          ..color = C.ink
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * 0.042;
    canvas.drawLine(Offset(s * 0.36, s * 0.415), Offset(s * 0.54, s * 0.415), lines);
    canvas.drawLine(Offset(s * 0.36, s * 0.495), Offset(s * 0.48, s * 0.495), lines);
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) => old.corner != corner;
}

// ---------------------------------------------------------------------------
// Dialogs
// ---------------------------------------------------------------------------

Future<V?> showAppDialog<V>({
  required BuildContext context,
  required String title,
  required String body,
  required List<Widget> actions,
}) {
  return showDialog<V>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          backgroundColor: C.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(R.l),
            side: const BorderSide(color: C.ink, width: Stroke.heavy),
          ),
          titlePadding: const EdgeInsets.fromLTRB(Sp.xl, Sp.xl, Sp.xl, 0),
          contentPadding: const EdgeInsets.fromLTRB(Sp.xl, Sp.m, Sp.xl, Sp.s),
          actionsPadding: const EdgeInsets.fromLTRB(Sp.m, 0, Sp.m, Sp.m),
          title: Text(title, style: T.title2),
          content: Text(body, style: T.callout),
          actions: actions,
        ),
  );
}
