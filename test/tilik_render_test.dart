import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/mascot/tilik_expression.dart';
import 'package:scam_hunter/mascot/tilik_view.dart';

/// Developer tool, not a regression test: writes contact sheets of the 12
/// poses so the character art can be inspected by eye.
///
///   flutter test test/tilik_render_test.dart --dart-define=RENDER_TILIK=FOLDER
const _out = String.fromEnvironment('RENDER_TILIK');

Future<void> _save(WidgetTester tester, GlobalKey key, String path) async {
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('render TILIK sheets', (tester) async {
    if (_out.isEmpty) return;
    final fullKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: RepaintBoundary(
            key: fullKey,
            child: Container(
              color: Colors.white,
              width: 1200,
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in TilikExpression.values)
                    TilikView(expression: e, height: 300, bust: false, lang: Lang.en),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _save(tester, fullKey, '$_out/tilik_full.png');

    final bustKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: RepaintBoundary(
            key: bustKey,
            child: Container(
              color: Colors.white,
              width: 1200,
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in TilikExpression.values) TilikView(expression: e, height: 150, lang: Lang.en),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _save(tester, bustKey, '$_out/tilik_bust.png');

    final smallKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: RepaintBoundary(
            key: smallKey,
            child: Container(
              color: Colors.white,
              width: 600,
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in TilikExpression.values) TilikView(expression: e, height: 56, lang: Lang.en),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _save(tester, smallKey, '$_out/tilik_small.png');
  });
}
