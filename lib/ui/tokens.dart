import 'package:flutter/material.dart';

/// Colour tokens: comic poster. Ink outlines on white paper, one yellow
/// identity colour, sky blue for secondary panels, and red and green only
/// where they mean SCAM and SAH.
abstract final class C {
  // Paper and ink (neutrals)
  static const ground = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF4F1E8); // newsprint: chat threads, quotes, tracks
  static const separator = Color(0xFFD9D5CA); // row dividers inside an inked panel
  static const ink = Color(0xFF141414); // text, outlines, hard shadows
  static const inkSecondary = Color(0xFF4B4A46);
  static const inkTertiary = Color(0xFF8A8780); // icons and decoration only, never text

  /// Interactive emphasis that isn't a fill: icons, text buttons, selection rings.
  static const action = ink;

  // Identity
  static const accent = Color(0xFFFFD43B); // yellow: the featured case, primary buttons, hints
  static const accentSoft = Color(0xFFFFF1B8); // selection fill, hint highlight
  static const sky = Color(0xFFBFE4FF); // secondary panels
  static const skySoft = Color(0xFFE3F3FF);

  // Meaning: SCAM (red) and SAH / trust (green)
  static const danger = Color(0xFFB42318); // red text and marks on white (AA)
  static const dangerFill = Color(0xFFE0392B); // stamp ink, pins
  static const dangerMark = Color(0xFFFFD6D1); // highlight behind a red flag
  static const success = Color(0xFF13703D); // green text on white (AA)
  static const successFill = Color(0xFF1E9B57);
  static const successMark = Color(0xFFCFF1DC);
  static const warning = Color(0xFF7A5A00); // dark amber text for hints on white (AA)
  static const warningMark = accentSoft;

  // Evidence surfaces
  static const smsIncoming = Color(0xFFFFFFFF);
  static const chatThread = sunken;
  static const outgoing = accent;
}

/// Spacing on a 4-point grid.
abstract final class Sp {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// Side margin for page content.
  static const gutter = 20.0;
}

abstract final class R {
  static const s = 6.0;
  static const m = 10.0;
  static const button = 12.0;
  static const l = 14.0;
  static const bubble = 18.0;
}

/// Ink outline widths and the hard offset shadow of pressable things.
abstract final class Stroke {
  static const line = 2.0;
  static const heavy = 2.5;
  static const shadow = Offset(3, 3);
  static const shadowLarge = Offset(5, 5);
  static const border = BorderSide(color: C.ink, width: line);
}

/// Type scale. Archivo (a poster grotesque with a width axis) speaks for
/// headings, numbers and stamps; Inter stays for reading text so long Malay
/// sentences remain easy for every age.
abstract final class T {
  static const _text = 'Inter';
  static const _display = 'Archivo';
  static const tabular = [FontFeature.tabularFigures()];

  static List<FontVariation> _arch(double weight, double width) => [
        FontVariation('wght', weight),
        FontVariation('wdth', width),
      ];

  static final largeTitle = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(850, 108),
    fontWeight: FontWeight.w800,
    fontSize: 32,
    letterSpacing: -0.6,
    height: 1.08,
    color: C.ink,
  );

  static final title1 = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(800, 104),
    fontWeight: FontWeight.w800,
    fontSize: 26,
    letterSpacing: -0.4,
    height: 1.12,
    color: C.ink,
  );

  static final title2 = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(750, 102),
    fontWeight: FontWeight.w700,
    fontSize: 20,
    letterSpacing: -0.2,
    height: 1.2,
    color: C.ink,
  );

  static const headline = TextStyle(
    fontFamily: _text,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    height: 1.3,
    color: C.ink,
  );

  static const body = TextStyle(
    fontFamily: _text,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.2,
    height: 1.47,
    color: C.ink,
  );

  static const callout = TextStyle(
    fontFamily: _text,
    fontSize: 15.5,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    height: 1.42,
    color: C.inkSecondary,
  );

  static const subhead = TextStyle(
    fontFamily: _text,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    height: 1.35,
    color: C.ink,
  );

  static const footnote = TextStyle(
    fontFamily: _text,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.38,
    color: C.inkSecondary,
  );

  static const caption = TextStyle(
    fontFamily: _text,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.3,
    color: C.inkSecondary,
  );

  static final button = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(800, 105),
    fontWeight: FontWeight.w800,
    fontSize: 17,
    letterSpacing: 0,
    height: 1.2,
  );

  /// Large score numeral on the result screen.
  static final numeral = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(900, 82),
    fontWeight: FontWeight.w900,
    fontSize: 80,
    letterSpacing: -2,
    height: 1.0,
    color: C.ink,
    fontFeatures: tabular,
  );

  /// Mid-size numbers (stats).
  static final stat = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(850, 90),
    fontWeight: FontWeight.w800,
    fontSize: 26,
    letterSpacing: -0.4,
    height: 1.05,
    color: C.ink,
    fontFeatures: tabular,
  );

  /// Rubber stamp lettering (SCAM! / SAH / SCAM?).
  static final stamp = TextStyle(
    fontFamily: _display,
    fontVariations: _arch(900, 112),
    fontWeight: FontWeight.w900,
    fontSize: 22,
    letterSpacing: 1.2,
    height: 1.0,
  );
}

abstract final class Motion {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);
  static const decelerate = Cubic(0.05, 0.7, 0.1, 1.0); // emphasized decelerate
  static const standard = Curves.easeOutCubic;
}
