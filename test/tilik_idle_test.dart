import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/app.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/gen/app_localizations.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/logic/progression.dart';
import 'package:scam_hunter/mascot/celebration.dart';
import 'package:scam_hunter/mascot/mascot_controller.dart';
import 'package:scam_hunter/mascot/mascot_reactions.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';
import 'package:scam_hunter/mascot/tilik_companion.dart';
import 'package:scam_hunter/mascot/tilik_expression.dart';
import 'package:scam_hunter/mascot/tilik_view.dart';
import 'package:scam_hunter/screens/investigation_screen.dart';
import 'package:scam_hunter/state/app_scope.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _static = 'assets/tilik/idle/tilik_idle_static.png';
const _frameMs = 180;

/// The pack's order, 01 to 08, by the file each frame is shown from.
const _packOrder = [
  _static,
  'assets/tilik/idle/tilik_idle_02.png',
  'assets/tilik/idle/tilik_idle_03.png',
  'assets/tilik/idle/tilik_idle_02.png',
  _static,
  'assets/tilik/idle/tilik_idle_06.png',
  'assets/tilik/idle/tilik_idle_07.png',
  'assets/tilik/idle/tilik_idle_06.png',
];

class _FailingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) =>
      tilikIdleSprite.frames.contains(key)
          ? Future<ByteData>.error(FlutterError('no asset: $key'))
          : rootBundle.load(key);
}

Widget _harness(Widget child, {AppState? state, bool reduce = false, AssetBundle? bundle, bool ticking = true}) {
  final app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    builder: (context, child) {
      Widget w = MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: child!);
      if (bundle != null) w = DefaultAssetBundle(bundle: bundle, child: w);
      return TickerMode(enabled: ticking, child: w);
    },
    home: Scaffold(body: Center(child: child)),
  );
  return state == null ? app : AppScope(state: state, child: app);
}

String _assetOf(Image image) => ((image.image as ResizeImage).imageProvider as AssetImage).assetName;

/// The pictures TILIK has in the tree, by file.
List<String> _loaded(WidgetTester tester) => [
  for (final i in tester.widgetList<Image>(find.byType(Image))) _assetOf(i),
];

/// The one picture that can be seen right now.
String _visible(WidgetTester tester) {
  final shown = [
    for (final o in tester.widgetList<Opacity>(
      find.descendant(of: find.byType(TilikAnimated), matching: find.byType(Opacity)),
    ))
      if (o.opacity == 1) _assetOf(o.child! as Image),
  ];
  expect(shown, hasLength(1), reason: 'exactly one frame is visible at a time');
  return shown.single;
}

/// Running tickers: one per animating TILIK.
int _tickers(WidgetTester tester) => tester.binding.transientCallbackCount;

Map<String, Object> _player({Map<String, Object> extra = const {}}) => {
  'lang': 'en',
  'onboarded': true,
  'progress': jsonEncode({
    'parcel_01': {'b': 80, 's': 2, 'c': true, 'a': 1},
  }),
  ...extra,
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'lang': 'en'}));

  group('the idle asset', () {
    test('plays the pack in its own order and timing, from five distinct pictures', () {
      expect([for (final i in tilikIdleSprite.sequence) tilikIdleSprite.frames[i]], _packOrder);
      expect(tilikIdleSprite.frameDuration, const Duration(milliseconds: _frameMs));
      expect(tilikIdleSprite.loop, const Duration(milliseconds: _frameMs * 8));
      expect(tilikIdleSprite.frames.toSet(), hasLength(5));
      expect(tilikIdleSprite.frames[tilikIdleSprite.still], _static, reason: 'the supplied static picture');
    });

    test('every picture is bundled, transparent and the same size', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      for (final path in tilikIdleSprite.frames) {
        final bytes = (await rootBundle.load(path)).buffer.asUint8List();
        // PNG header: width and height at bytes 16 to 24, colour type 6 = RGBA.
        final header = ByteData.sublistView(bytes, 16, 26);
        expect(header.getUint32(0), tilikIdleSprite.size.width, reason: path);
        expect(header.getUint32(4), tilikIdleSprite.size.height, reason: path);
        expect(bytes[25], 6, reason: '$path has an alpha channel');
      }
    });

    test('frames are decoded at the size they are shown, shared between nearby sizes, never above the original', () {
      const size = Size(461, 576);
      expect(tilikDecodeWidth(45, 2.75, size), 128);
      expect(tilikDecodeWidth(44, 2.75, size), 128, reason: 'nearly the same size shares one decoded copy');
      expect(tilikDecodeWidth(67, 3, size), 256);
      expect(tilikDecodeWidth(400, 3, size), 461);
      expect(tilikFigureWidth(576), closeTo(461, 0.001));
    });
  });

  group('TilikAnimated idle', () {
    testWidgets('loops the frames in order, one visible at a time, at 180 ms each', (tester) async {
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120)));
      expect(_loaded(tester), tilikIdleSprite.frames, reason: 'each picture once, kept for the whole loop');
      final seen = <String>[];
      for (var i = 0; i < 16; i++) {
        seen.add(_visible(tester));
        await tester.pump(const Duration(milliseconds: _frameMs));
      }
      expect(seen, [..._packOrder, ..._packOrder], reason: 'and then it starts again');
      expect(_loaded(tester), tilikIdleSprite.frames, reason: 'no picture is loaded twice');
    });

    testWidgets('keeps one size for every frame and for the static picture', (tester) async {
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120)));
      final moving = tester.getSize(find.byType(TilikAnimated));
      await tester.pump(const Duration(milliseconds: _frameMs * 2));
      expect(tester.getSize(find.byType(TilikAnimated)), moving);
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120), reduce: true));
      expect(tester.getSize(find.byType(TilikAnimated)), moving);
      expect(moving, Size(tilikFigureWidth(120), 120));
    });

    testWidgets('with reduced motion it shows the static picture, loads nothing else and does not tick', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120), reduce: true));
      expect(_loaded(tester), [_static]);
      expect(_tickers(tester), 0);
      await tester.pump(const Duration(seconds: 2));
      expect(_loaded(tester), [_static]);
    });

    testWidgets('the app setting for reduced motion gives the same static picture', (tester) async {
      SharedPreferences.setMockInitialValues(_player(extra: {'reduceMotion': true}));
      final state = await AppState.load();
      expect(state.reduceMotion, isTrue);
      await tester.pumpWidget(ScamHunterApp(state: state));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.byType(TilikAnimated), findsWidgets);
      expect(_loaded(tester).where((a) => a.contains('/idle/')).toSet(), {_static});
    });

    testWidgets('turning reduced motion on and off stops and restarts the same loop', (tester) async {
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120)));
      expect(_tickers(tester), 1);
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120), reduce: true));
      expect(_tickers(tester), 0);
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120)));
      expect(_tickers(tester), 1);
    });

    testWidgets('pauses where tickers are off (a hidden tab or a covered page)', (tester) async {
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120), ticking: false));
      final first = _visible(tester);
      await tester.pump(const Duration(milliseconds: _frameMs * 3));
      expect(_visible(tester), first);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('one clock per TILIK, however often its screen rebuilds', (tester) async {
      late StateSetter rebuild;
      var n = 0;
      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return Column(mainAxisSize: MainAxisSize.min, children: [Text('$n'), const TilikAnimated(height: 80)]);
            },
          ),
        ),
      );
      expect(_tickers(tester), 1);
      for (var i = 0; i < 5; i++) {
        rebuild(() => n++);
        await tester.pump(const Duration(milliseconds: 50));
        expect(_tickers(tester), 1);
      }
      expect(_loaded(tester), tilikIdleSprite.frames);
    });

    testWidgets('is read to screen readers once, as TILIK standing calmly', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120), state: await AppState.load()));
      expect(find.bySemanticsLabel('TILIK stands calmly'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(TilikAnimated)),
        matchesSemantics(label: 'TILIK stands calmly', isImage: true),
      );
      await tester.pumpWidget(
        _harness(const TilikAnimated(height: 120, semanticLabel: 'TILIK, your partner'), state: await AppState.load()),
      );
      expect(find.bySemanticsLabel('TILIK, your partner'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('if the pictures cannot be loaded, the drawn TILIK stands in at the same size', (tester) async {
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120), bundle: _FailingBundle()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(TilikView), findsWidgets);
      expect(tester.getSize(find.byType(TilikAnimated)), Size(tilikFigureWidth(120), 120));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the states without pictures yet show the drawn pose and run no clock', (tester) async {
      for (final state in TilikAnimationState.values.where((s) => s != TilikAnimationState.idle)) {
        await tester.pumpWidget(_harness(TilikAnimated(state: state, height: 120)));
        final view = tester.widget<TilikView>(find.byType(TilikView));
        expect(view.expression, state.expression, reason: '$state');
        expect(find.byType(Image), findsNothing, reason: '$state');
        expect(_tickers(tester), 0, reason: '$state');
      }
      // And back to idle, from the first frame.
      await tester.pumpWidget(_harness(const TilikAnimated(height: 120)));
      expect(_visible(tester), _static);
      expect(_tickers(tester), 1);
    });
  });

  group('TILIK in the investigation', () {
    Widget companion(MascotController c, {bool reduce = false, AppState? state}) =>
        _harness(TilikCompanion(controller: c, collapsed: false, onToggle: () {}), state: state, reduce: reduce);

    testWidgets('rests in idle when a case starts', (tester) async {
      final c = MascotController(start: GameEvent.caseStarted);
      await tester.pumpWidget(companion(c, state: await AppState.load()));
      expect(find.byType(TilikAnimated), findsOneWidget);
      expect(find.byType(TilikView), findsNothing);
      expect(find.text('TILIK says'), findsOneWidget, reason: 'his opening line is shown');
    });

    testWidgets('a reaction takes over from idle, then TILIK settles back while his words stay', (tester) async {
      final c = MascotController(start: GameEvent.caseStarted);
      await tester.pumpWidget(companion(c, state: await AppState.load()));
      c.onEvent(GameEvent.clueFound);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TilikAnimated), findsNothing, reason: 'the reaction has priority');
      expect(tester.widget<TilikView>(find.byType(TilikView)).expression, c.expression);
      final said = c.reaction!.line.of(Lang.en);

      await tester.pump(reactionHold);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TilikAnimated), findsOneWidget, reason: 'back to idle after the reaction');
      expect(find.byType(TilikView), findsNothing);
      expect(find.text(said), findsOneWidget, reason: 'what TILIK said stays on screen');
    });

    testWidgets('a new reaction during the hold starts the hold again', (tester) async {
      final c = MascotController(start: GameEvent.caseStarted);
      await tester.pumpWidget(companion(c, state: await AppState.load()));
      c.onEvent(GameEvent.clueFound);
      await tester.pump();
      await tester.pump(reactionHold - const Duration(milliseconds: 600));
      c.onEvent(GameEvent.decoySelected);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.byType(TilikAnimated), findsNothing, reason: 'the second reaction gets its full time');
      await tester.pump(reactionHold);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(TilikAnimated), findsOneWidget);
    });

    testWidgets('with reduced motion the pose still changes and returns, with no animation', (tester) async {
      final c = MascotController(start: GameEvent.caseStarted);
      await tester.pumpWidget(companion(c, reduce: true, state: await AppState.load()));
      c.onEvent(GameEvent.decoySelected);
      await tester.pump();
      expect(find.byType(TilikView), findsOneWidget);
      await tester.pump(reactionHold + const Duration(milliseconds: 100));
      await tester.pump();
      expect(find.byType(TilikAnimated), findsOneWidget);
      expect(_loaded(tester), [_static]);
      expect(_tickers(tester), 0);
    });

    testWidgets('the portrait keeps its place while the pose changes', (tester) async {
      final c = MascotController(start: GameEvent.caseStarted);
      await tester.pumpWidget(companion(c, reduce: true, state: await AppState.load()));
      final idleBox = tester.getRect(find.byType(AnimatedSwitcher).first);
      c.onEvent(GameEvent.hintUsed);
      await tester.pump();
      expect(tester.getRect(find.byType(AnimatedSwitcher).first), idleBox);
    });

    testWidgets('the investigation screen opens with TILIK at rest', (tester) async {
      SharedPreferences.setMockInitialValues(_player());
      final state = await AppState.load();
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: InvestigationScreen(scamCase: allCases.first),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TilikAnimated), findsOneWidget);
      expect(_tickers(tester), greaterThanOrEqualTo(1));
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('TILIK idle on the main screens', () {
    Future<AppState> open(WidgetTester tester, {Map<String, Object> extra = const {}}) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(_player(extra: extra));
      final state = await AppState.load();
      await tester.pumpWidget(ScamHunterApp(state: state));
      // Past the splash and its page transition; TILIK keeps moving, so the
      // screen never settles and is pumped by time instead.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      return state;
    }

    Future<void> tab(WidgetTester tester, String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Finder onScreen(String screen) => find.descendant(
      of: find.byWidgetPredicate((w) => w.runtimeType.toString() == screen),
      matching: find.byType(TilikAnimated, skipOffstage: false),
    );

    testWidgets('Home, Cases and Learn each have one idle TILIK; Profile has none', (tester) async {
      await open(tester);
      final hits = <String, int>{};
      for (final (label, screen) in [
        ('Home', 'HomeScreen'),
        ('Cases', 'CaseListScreen'),
        ('Learn', 'LearnScreen'),
        ('Profile', 'ProfileScreen'),
      ]) {
        await tab(tester, label);
        hits[label] = tester.widgetList(onScreen(screen)).length;
      }
      expect(hits, {'Home': 1, 'Cases': 1, 'Learn': 1, 'Profile': 0});
    });

    testWidgets('only the visible tab keeps its TILIK moving', (tester) async {
      await open(tester);
      // Three idle TILIKs are built (Home, Cases, Learn) but only one runs.
      expect(find.byType(TilikAnimated, skipOffstage: false), findsNWidgets(3));
      for (final label in ['Home', 'Cases', 'Learn', 'Profile']) {
        await tab(tester, label);
        final moving = [
          for (final e in find.byType(TilikAnimated, skipOffstage: false).evaluate())
            if (TickerMode.of(e)) e,
        ];
        expect(moving.length, label == 'Profile' ? 0 : 1, reason: label);
      }
    });

    testWidgets('Home: TILIK is idle while the daily mission is under way, not once it can be claimed', (tester) async {
      await open(tester);
      expect(onScreen('HomeScreen'), findsOneWidget);
      final under = tester.getRect(find.byType(TilikAnimated).first);

      await open(
        tester,
        extra: {'missionDate': dateKey(DateTime.now()), 'missionProgress': 3, 'missionClaimed': false},
      );
      expect(onScreen('HomeScreen'), findsNothing, reason: 'a finished mission is cheered, not idle');
      final cheer = find.byWidgetPredicate((w) => w is TilikView && w.expression == TilikExpression.celebrating);
      expect(cheer, findsOneWidget);
      // Same box, so the card does not jump.
      final box = find.ancestor(of: cheer, matching: find.byWidgetPredicate((w) => w is SizedBox && w.height == 84));
      expect(tester.getSize(box).width, moreOrLessEquals(under.width));
      expect(tester.getSize(box).height, moreOrLessEquals(under.height));
    });

    testWidgets('Home: the idle TILIK steps aside, paused, while a level-up is being celebrated', (tester) async {
      final state = await open(tester);
      Element idle() => find.byType(TilikAnimated, skipOffstage: false).evaluate().first;
      expect(TickerMode.of(idle()), isTrue);
      state.celebrations.enqueue([
        const CelebrationEvent(kind: CelebrationKind.levelUp, id: 'level:test', onHome: true),
      ]);
      await tester.pump();
      await tester.pump();
      final hidden = tester.widget<Visibility>(
        find.ancestor(of: find.byType(TilikAnimated).first, matching: find.byType(Visibility)).first,
      );
      expect(hidden.visible, isFalse, reason: 'the celebration has priority');
      expect(TickerMode.of(idle()), isFalse, reason: 'and the idle loop does not run underneath');
      state.celebrations.cancel();
      await tester.pump();
      expect(TickerMode.of(idle()), isTrue, reason: 'idle comes back afterwards');
    });
  });
}
