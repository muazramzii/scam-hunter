import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/ui/motion.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';

Widget _host(Widget child, {bool reduce = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduce),
  child: Directionality(textDirection: TextDirection.ltr, child: Center(child: child)),
);

double _opacityOf(WidgetTester tester, Finder f) =>
    tester.widget<Opacity>(find.ancestor(of: f, matching: find.byType(Opacity)).first).opacity;

void main() {
  // These tests wait for screens to settle; TILIK's idle loop would never let them.
  setUp(() => TilikAnimated.debugLoop = false);
  tearDown(() => TilikAnimated.debugLoop = true);
  testWidgets('Reveal starts hidden, waits for its delay, then settles fully visible', (tester) async {
    await tester.pumpWidget(_host(const Reveal(delay: Duration(milliseconds: 200), child: Text('x'))));
    expect(_opacityOf(tester, find.text('x')), 0);
    await tester.pump(const Duration(milliseconds: 150));
    expect(_opacityOf(tester, find.text('x')), 0);
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, find.text('x')), 1);
  });

  testWidgets('Reveal shows content at once with reduced motion or when disabled', (tester) async {
    await tester.pumpWidget(_host(const Reveal(delay: Duration(seconds: 1), child: Text('a')), reduce: true));
    expect(_opacityOf(tester, find.text('a')), 1);
    await tester.pumpWidget(_host(const Reveal(key: ValueKey('b'), enabled: false, child: Text('b'))));
    expect(_opacityOf(tester, find.text('b')), 1);
  });

  testWidgets('CountUp rolls from its start to the target value', (tester) async {
    await tester.pumpWidget(_host(const CountUp(value: 80, from: 0, style: TextStyle())));
    expect(find.text('0'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('80'), findsOneWidget);

    await tester.pumpWidget(_host(const CountUp(value: 95, from: 0, style: TextStyle())));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('95'), findsNothing); // still rolling up from 80
    await tester.pumpAndSettle();
    expect(find.text('95'), findsOneWidget);
  });

  testWidgets('CountUp jumps straight to the value with reduced motion', (tester) async {
    await tester.pumpWidget(_host(const CountUp(value: 42, from: 0, style: TextStyle()), reduce: true));
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('one-shot effects finish and leave no pending timers', (tester) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 300,
          height: 400,
          child: Column(
            children: [
              AnimatedCheck(delay: Duration(milliseconds: 300)),
              AttentionPulse(child: Text('next')),
              PopIn(delay: Duration(milliseconds: 100), child: Text('pop')),
              Shake(trigger: 1, child: Text('shake')),
              Expanded(child: ConfettiBurst()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('next'), findsOneWidget);
    expect(_opacityOf(tester, find.text('pop')), 1);
  });
}
