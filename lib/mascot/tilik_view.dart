import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../state/app_scope.dart';
import '../ui/motion.dart';
import 'tilik_expression.dart';
import 'tilik_painter.dart';

/// TILIK in one of his poses.
///
/// [bust] shows head and shoulders for small portraits; the full figure shows
/// the whole saddle marking and is used for story scenes and milestones.
/// The art is vector, so there is always a static version. [animateIn] adds a
/// single small pop, and is skipped when reduced motion is on.
class TilikView extends StatelessWidget {
  const TilikView({
    super.key,
    required this.expression,
    this.height = 96,
    this.bust = true,
    this.animateIn = false,
    this.lang,
  });

  final TilikExpression expression;
  final double height;
  final bool bust;
  final bool animateIn;

  /// Language for the screen-reader label. Defaults to the app's language.
  final Lang? lang;

  @override
  Widget build(BuildContext context) {
    final language = lang ?? context.getInheritedWidgetOfExactType<AppScope>()?.notifier?.lang ?? Lang.ms;
    final width = height * (bust ? 212 / 206 : 240 / 300);
    final art = Semantics(
      image: true,
      label: expression.description.of(language),
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            width: width,
            height: height,
            child: CustomPaint(painter: TilikPainter(expression: expression, bust: bust)),
          ),
        ),
      ),
    );
    return animateIn ? PopIn(from: 0.8, child: art) : art;
  }
}
