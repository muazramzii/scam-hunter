import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/l10n/gen/app_localizations.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/mascot/mascot_controller.dart';
import 'package:scam_hunter/mascot/mascot_reactions.dart';
import 'package:scam_hunter/mascot/tilik_companion.dart';
import 'package:scam_hunter/mascot/tilik_expression.dart';
import 'package:scam_hunter/mascot/tilik_view.dart';
import 'package:scam_hunter/state/app_scope.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';

Widget _harness(Widget child, {AppState? state, bool disableAnimations = false}) {
  final app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    builder:
        (context, child) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations), child: child!),
    home: Scaffold(body: Center(child: child)),
  );
  return state == null ? app : AppScope(state: state, child: app);
}

void main() {
  // These tests wait for screens to settle; TILIK's idle loop would never let them.
  setUp(() => TilikAnimated.debugLoop = false);
  tearDown(() => TilikAnimated.debugLoop = true);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('expressions', () {
    test('there are the 12 blueprint poses with unique ids', () {
      expect(TilikExpression.values.length, 12);
      expect(TilikExpression.values.map((e) => e.id).toSet().length, 12);
      expect(
        TilikExpression.values.map((e) => e.id),
        containsAll([
          'tilik_idle',
          'tilik_happy',
          'tilik_thinking',
          'tilik_suspicious',
          'tilik_surprised',
          'tilik_warning',
          'tilik_found_clue',
          'tilik_hint',
          'tilik_encouraging',
          'tilik_celebrating',
          'tilik_proud',
          'tilik_legitimate',
        ]),
      );
    });

    test('an unknown id falls back to idle instead of failing', () {
      expect(TilikExpression.fromId('tilik_from_the_future'), TilikExpression.idle);
      expect(TilikExpression.fromId(null), TilikExpression.idle);
      expect(TilikExpression.fromId('tilik_hint'), TilikExpression.hint);
    });

    test('every pose has a screen-reader description in both languages', () {
      for (final e in TilikExpression.values) {
        expect(e.description.ms.trim(), isNotEmpty, reason: e.id);
        expect(e.description.en.trim(), isNotEmpty, reason: e.id);
      }
    });
  });

  group('reactions', () {
    test('every game event has at least one reaction with both languages', () {
      for (final e in GameEvent.values) {
        final options = mascotReactions[e];
        expect(options, isNotNull, reason: '$e has no reaction');
        expect(options!, isNotEmpty);
        for (final r in options) {
          expect(r.line.ms.trim(), isNotEmpty, reason: '$e');
          expect(r.line.en.trim(), isNotEmpty, reason: '$e');
        }
      }
    });

    test('the blueprint mapping holds for the key events', () {
      expect(mascotReactions[GameEvent.evidenceOpened]!.first.expression, TilikExpression.thinking);
      expect(mascotReactions[GameEvent.firstClueFound]!.first.expression, TilikExpression.foundClue);
      expect(mascotReactions[GameEvent.goodSignFound]!.first.expression, TilikExpression.legitimate);
      expect(mascotReactions[GameEvent.decoySelected]!.first.expression, TilikExpression.encouraging);
      expect(mascotReactions[GameEvent.hintUsed]!.first.expression, TilikExpression.hint);
      expect(mascotReactions[GameEvent.allEvidenceFound]!.first.expression, TilikExpression.proud);
      expect(mascotReactions[GameEvent.verdictCorrect]!.first.expression, TilikExpression.happy);
      expect(mascotReactions[GameEvent.verdictIncorrect]!.first.expression, TilikExpression.encouraging);
      expect(mascotReactions[GameEvent.actionBest]!.first.expression, TilikExpression.celebrating);
    });

    test('nothing TILIK says shames the player', () {
      final banned = RegExp(
        r'bodoh|stupid|how could you|sepatutnya tahu|should have known|idiot|pathetic',
        caseSensitive: false,
      );
      for (final options in mascotReactions.values) {
        for (final r in options) {
          expect(banned.hasMatch(r.line.ms), isFalse, reason: r.line.ms);
          expect(banned.hasMatch(r.line.en), isFalse, reason: r.line.en);
        }
      }
    });

    test('every spoken line has a caption in both languages', () {
      for (final v in TilikVoice.values) {
        expect(v.caption.ms.trim(), isNotEmpty, reason: v.name);
        expect(v.caption.en.trim(), isNotEmpty, reason: v.name);
      }
      for (final options in mascotReactions.values) {
        for (final r in options.where((r) => r.voice != null)) {
          expect(r.line.ms, isNotEmpty); // the reaction is always shown as text as well
        }
      }
    });
  });

  group('MascotController', () {
    test('cycles through variants and never repeats the line on screen', () {
      final c = MascotController();
      final seen = <String>[];
      for (var i = 0; i < 6; i++) {
        seen.add(c.onEvent(GameEvent.clueFound).line.en);
      }
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i], isNot(seen[i - 1]), reason: 'repeated at $i: $seen');
      }
      expect(seen.toSet().length, greaterThan(1));
    });

    test('a single-variant event repeats only because it is asked for again', () {
      final c = MascotController();
      expect(c.onEvent(GameEvent.hintUsed).expression, TilikExpression.hint);
      expect(c.onEvent(GameEvent.hintUsed).expression, TilikExpression.hint);
    });

    test('stamp rises with every reaction and listeners hear about it', () {
      final c = MascotController();
      var heard = 0;
      c.addListener(() => heard++);
      expect(c.stamp, 0);
      c.onEvent(GameEvent.caseStarted);
      c.onEvent(GameEvent.firstClueFound);
      expect(c.stamp, 2);
      expect(heard, 2);
      expect(c.expression, TilikExpression.foundClue);
      expect(c.lastEvent, GameEvent.firstClueFound);
      expect(c.countOf(GameEvent.firstClueFound), 1);
    });

    test('starts idle before anything has happened', () {
      expect(MascotController().expression, TilikExpression.idle);
      expect(MascotController().reaction, isNull);
    });
  });

  group('TilikView', () {
    testWidgets('draws every pose, full and bust, without errors', (tester) async {
      for (final bust in [true, false]) {
        await tester.pumpWidget(
          _harness(
            Wrap(children: [for (final e in TilikExpression.values) TilikView(expression: e, height: 120, bust: bust)]),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(CustomPaint), findsWidgets);
      }
    });

    testWidgets('survives very small and large sizes', (tester) async {
      await tester.pumpWidget(
        _harness(
          Row(
            children: [
              const TilikView(expression: TilikExpression.happy, height: 16),
              const TilikView(expression: TilikExpression.celebrating, height: 600, bust: false),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('has a screen-reader label in each language', (tester) async {
      await tester.pumpWidget(_harness(const TilikView(expression: TilikExpression.hint, lang: Lang.en)));
      expect(find.bySemanticsLabel('TILIK gives a hint'), findsOneWidget);
      await tester.pumpWidget(_harness(const TilikView(expression: TilikExpression.hint, lang: Lang.ms)));
      expect(find.bySemanticsLabel('TILIK memberi petunjuk'), findsOneWidget);
    });

    testWidgets('with reduced motion the pop-in is skipped: the static art is there at once', (tester) async {
      await tester.pumpWidget(
        _harness(const TilikView(expression: TilikExpression.happy, animateIn: true), disableAnimations: true),
      );
      final opacity = tester.widget<Opacity>(find.byType(Opacity).first);
      expect(opacity.opacity, 1.0);
    });
  });

  group('TilikCompanion', () {
    testWidgets('shows what TILIK says and collapses to the portrait', (tester) async {
      SharedPreferences.setMockInitialValues({'lang': 'en'});
      final state = await AppState.load();
      final c = MascotController(start: GameEvent.hintUsed);
      var collapsed = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder:
              (context, setState) => _harness(
                TilikCompanion(
                  controller: c,
                  collapsed: collapsed,
                  onToggle: () => setState(() => collapsed = !collapsed),
                ),
                state: state,
              ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TILIK says'), findsOneWidget);
      expect(find.text('Take a closer look at this part.'), findsOneWidget);
      // Once everything has settled the hint pose has passed and TILIK is back at rest.
      expect(find.byType(TilikAnimated), findsOneWidget);

      await tester.tap(find.byTooltip('Hide TILIK'));
      await tester.pumpAndSettle();
      expect(find.text('Take a closer look at this part.'), findsNothing);
      expect(find.byType(TilikAnimated), findsOneWidget);
    });

    testWidgets('takes no space at all when switched off in Settings', (tester) async {
      SharedPreferences.setMockInitialValues({'companion': false});
      final state = await AppState.load();
      await tester.pumpWidget(
        _harness(
          TilikCompanion(controller: MascotController(start: GameEvent.hintUsed), collapsed: false, onToggle: () {}),
          state: state,
        ),
      );
      expect(find.byType(TilikView), findsNothing);
      expect(find.byType(TilikAnimated), findsNothing);
      expect(tester.getSize(find.byType(TilikCompanion)), Size.zero);
    });
  });
}
