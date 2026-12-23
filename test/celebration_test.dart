import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/gen/app_localizations.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/logic/progression.dart';
import 'package:scam_hunter/logic/scoring.dart';
import 'package:scam_hunter/mascot/celebration.dart';
import 'package:scam_hunter/mascot/celebration_events.dart';
import 'package:scam_hunter/mascot/celebration_widgets.dart';
import 'package:scam_hunter/mascot/tilik_view.dart';
import 'package:scam_hunter/models/case_model.dart';
import 'package:scam_hunter/screens/result_screen.dart';
import 'package:scam_hunter/state/app_scope.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:scam_hunter/app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';

/// The safe action of the first case, and the unsafe one.
final _bestAction = allCases.first.actions.indexWhere((a) => a.quality == ActionQuality.best);
final _badAction = allCases.first.actions.indexWhere((a) => a.quality == ActionQuality.bad);

CaseResult _result({bool verdict = true, int score = 100, String caseId = 'parcel_01', int? action}) => CaseResult(
  caseId: caseId,
  foundClueIds: const {},
  falseFlags: 0,
  hintsUsed: 0,
  verdictCorrect: verdict,
  actionIndex: action ?? _bestAction,
  breakdown: ScoreBreakdown(evidence: score, verdict: 0, action: 0, penalty: 0),
);

RewardSummary _reward({
  bool level = false,
  List<Achievement> achievements = const [],
  bool mission = false,
  Chapter? chapter,
}) => RewardSummary(
  xpGained: 10,
  coinsGained: 0,
  levelBefore: 1,
  levelAfter: level ? 2 : 1,
  newAchievements: achievements,
  missionCompleted: mission,
  firstClear: true,
  chapterCompleted: chapter,
);

List<CelebrationKind> _kinds(List<CelebrationEvent> e) => [for (final x in e) x.kind];

Widget _bannerHarness(AppState state, {bool reduce = false, AssetBundle? bundle}) => AppScope(
  state: state,
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    builder: (context, child) {
      final media = MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: child!);
      return bundle == null ? media : DefaultAssetBundle(bundle: bundle, child: media);
    },
    home: const Scaffold(body: Center(child: CelebrationBanner(child: Text('claimed')))),
  ),
);

/// Builds the player for a newly queued event and gives its clock its first tick.
Future<void> _start(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// Lets everything queued play out, one after another.
Future<void> _drain(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

/// The asset of the frame that is currently visible (its fade is fully opaque).
List<String> _visibleFrames(WidgetTester tester) {
  final out = <String>[];
  for (final e in find.byType(Image).evaluate()) {
    var opaque = true;
    var counted = false;
    e.visitAncestorElements((a) {
      final w = a.widget;
      if (w is Opacity && !counted) {
        counted = true;
        opaque = w.opacity == 1;
        return false;
      }
      return true;
    });
    if (opaque) {
      final image = (e.widget as Image).image;
      if (image is ResizeImage && image.imageProvider is AssetImage) {
        out.add((image.imageProvider as AssetImage).assetName);
      } else if (image is AssetImage) {
        out.add(image.assetName);
      }
    }
  }
  return out;
}

/// Everything loads as usual except TILIK's celebration frames.
class _FailingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) =>
      celebrateFrameAssets.contains(key)
          ? Future<ByteData>.error(FlutterError('no asset: $key'))
          : rootBundle.load(key);
}

void main() {
  // These tests wait for screens to settle; TILIK's idle loop would never let them.
  setUp(() => TilikAnimated.debugLoop = false);
  tearDown(() => TilikAnimated.debugLoop = true);
  setUp(() => SharedPreferences.setMockInitialValues({'lang': 'en', 'onboarded': true}));

  // -------------------------------------------------------------------------
  group('which celebrations an event earns', () {
    const ch = Chapter(number: 2, title: Lx.empty, summary: Lx.empty, caseIds: []);

    test('a correct case earns a plain celebration, a high score a stronger one', () {
      final plain = celebrationsFor(reward: _reward(), result: _result(score: 60), attempts: 1, today: '2026-12-07');
      expect(_kinds(plain), [CelebrationKind.caseComplete]);
      final high = celebrationsFor(reward: _reward(), result: _result(score: 95), attempts: 1, today: '2026-12-07');
      expect(_kinds(high), [CelebrationKind.highScore]);
      expect(CelebrationKind.highScore.strong, isTrue);
      expect(CelebrationKind.caseComplete.strong, isFalse);
    });

    test('a wrong verdict earns nothing unless a real milestone happened', () {
      expect(celebrationsFor(reward: _reward(), result: _result(verdict: false), attempts: 1, today: 'd'), isEmpty);
      final withAchievement = celebrationsFor(
        reward: _reward(achievements: [Achievement.firstCase]),
        result: _result(verdict: false),
        attempts: 1,
        today: 'd',
      );
      expect(_kinds(withAchievement), [CelebrationKind.achievement]);
    });

    test('everything at once: the biggest moment plays, a second only if it is also progress', () {
      final all = celebrationsFor(
        reward: _reward(level: true, achievements: [Achievement.perfect], mission: true, chapter: ch),
        result: _result(),
        attempts: 1,
        today: 'd',
      );
      expect(_kinds(all), [CelebrationKind.chapterComplete, CelebrationKind.levelUp]);

      expect(
        _kinds(
          celebrationsFor(reward: _reward(level: true, mission: true), result: _result(), attempts: 1, today: 'd'),
        ),
        [CelebrationKind.levelUp],
        reason: 'the daily challenge and the score are not played on top of a level-up',
      );
      expect(_kinds(celebrationsFor(reward: _reward(mission: true), result: _result(), attempts: 1, today: 'd')), [
        CelebrationKind.dailyChallenge,
      ]);
      expect(
        _kinds(
          celebrationsFor(
            reward: _reward(achievements: [Achievement.perfect]),
            result: _result(),
            attempts: 1,
            today: 'd',
          ),
        ),
        [CelebrationKind.achievement],
      );
    });

    test('an unsafe action is not cheered, but a real milestone still is', () {
      expect(
        celebrationsFor(reward: _reward(), result: _result(), attempts: 1, today: 'd', riskyAction: true),
        isEmpty,
      );
      final level = celebrationsFor(
        reward: _reward(level: true),
        result: _result(),
        attempts: 1,
        today: 'd',
        riskyAction: true,
      );
      expect(_kinds(level), [CelebrationKind.levelUp]);
      expect(level.single.onHome, isFalse);
      expect(levelUpEvent(2).onHome, isTrue, reason: 'the Home claim plays in the daily card');
    });

    test('priority runs from chapter down to a plain case', () {
      expect(CelebrationKind.values.last, CelebrationKind.chapterComplete);
      expect(CelebrationKind.values.first, CelebrationKind.caseComplete);
      expect(CelebrationKind.levelUp.index, greaterThan(CelebrationKind.achievement.index));
      expect(CelebrationKind.achievement.index, greaterThan(CelebrationKind.dailyChallenge.index));
    });

    test('the lead time applies to the first, and a short gap to the second', () {
      final events = celebrationsFor(
        reward: _reward(level: true, chapter: ch),
        result: _result(),
        attempts: 1,
        today: 'd',
        lead: const Duration(seconds: 2),
      );
      expect(events.first.lead, const Duration(seconds: 2));
      expect(events.last.lead, celebrationGap);
    });

    test('ids belong to the real event: same event, same id; a new attempt, a new id', () {
      String id(int attempts, {String today = 'd'}) =>
          celebrationsFor(reward: _reward(), result: _result(), attempts: attempts, today: today).single.id;
      expect(id(1), id(1));
      expect(id(1), isNot(id(2)));
      final daily1 = celebrationsFor(
        reward: _reward(mission: true),
        result: _result(),
        attempts: 1,
        today: '2026-12-07',
      );
      final daily2 = celebrationsFor(
        reward: _reward(mission: true),
        result: _result(),
        attempts: 1,
        today: '2026-12-08',
      );
      expect(daily1.single.id, isNot(daily2.single.id));
    });

    test('every kind has a caption in both languages', () {
      for (final k in CelebrationKind.values) {
        expect(k.caption.ms.trim(), isNotEmpty, reason: '$k');
        expect(k.caption.en.trim(), isNotEmpty, reason: '$k');
      }
    });
  });

  // -------------------------------------------------------------------------
  group('CelebrationController', () {
    CelebrationEvent e(String id, [CelebrationKind k = CelebrationKind.caseComplete]) =>
        CelebrationEvent(kind: k, id: id);

    test('plays events in order and ignores one it has already accepted', () {
      final c = CelebrationController();
      expect(c.enqueue([e('a'), e('b')]), 2);
      expect(c.active?.id, 'a');
      expect(c.waiting, 1);
      expect(c.enqueue([e('a'), e('b')]), 0, reason: 'duplicates, even while playing, are refused');
      c.finish('b'); // not the one playing: ignored
      expect(c.active?.id, 'a');
      c.finish('a');
      expect(c.active?.id, 'b');
      c.finish('b');
      expect(c.active, isNull);
      expect(c.enqueue([e('a')]), 0, reason: 'an event never plays twice in a session');
    });

    test('cancelling stops everything but does not allow a replay later', () {
      final c = CelebrationController();
      c.enqueue([e('a'), e('b')]);
      c.cancel();
      expect(c.active, isNull);
      expect(c.waiting, 0);
      expect(c.enqueue([e('a'), e('b')]), 0);
    });

    test('resetting forgets what was accepted (after a progress reset)', () {
      final c = CelebrationController();
      c.enqueue([e('a')]);
      c.reset();
      expect(c.active, isNull);
      expect(c.enqueue([e('a')]), 1);
    });

    test('listeners hear about each change, and not about nothing happening', () {
      final c = CelebrationController();
      var n = 0;
      c.addListener(() => n++);
      c.cancel();
      expect(n, 0);
      c.enqueue([e('a')]);
      expect(n, 1);
      c.enqueue([e('a')]);
      expect(n, 1);
      c.finish('a');
      expect(n, 2);
    });

    test('AppState owns one controller, and resetting progress clears it', () async {
      final app = await AppState.load();
      app.celebrations.enqueue([e('x')]);
      app.resetProgress();
      expect(app.celebrations.active, isNull);
      expect(app.celebrations.enqueue([e('x')]), 1);
    });
  });

  // -------------------------------------------------------------------------
  group('timing and assets', () {
    test('a big moment plays longer than a plain one, and motion-free mode is a still', () {
      const plain = CelebrationEvent(kind: CelebrationKind.caseComplete, id: 'p');
      const big = CelebrationEvent(kind: CelebrationKind.chapterComplete, id: 'b', lead: Duration(seconds: 1));
      expect(frameSequence(strong: false), [0, 1, 2, 3]);
      expect(frameSequence(strong: true), [0, 1, 2, 3, 2, 3]);
      expect(celebrationDuration(plain, reducedMotion: false), const Duration(milliseconds: 2560));
      expect(celebrationDuration(big, reducedMotion: false), const Duration(milliseconds: 1000 + 3560));
      expect(celebrationDuration(big, reducedMotion: true), const Duration(milliseconds: 1000 + 2200));
    });

    test('the four frames exist, are 562x443, and keep a transparent background', () {
      expect(celebrateFrameAssets.length, 4);
      for (final path in celebrateFrameAssets) {
        final bytes = File(path).readAsBytesSync();
        final data = ByteData.sublistView(Uint8List.fromList(bytes));
        expect(bytes.sublist(1, 4), 'PNG'.codeUnits, reason: path);
        expect([data.getUint32(16), data.getUint32(20)], [562, 443], reason: path);
        expect(bytes[25], 3, reason: '$path is a palette PNG');
        expect(
          latin1.decode(bytes, allowInvalid: true).contains('tRNS'),
          isTrue,
          reason: '$path lost its transparency',
        );
        expect(bytes.length, lessThan(60 * 1024), reason: '$path is small enough to keep memory low');
      }
    });

    test('the original pack is kept as source and is not bundled twice', () {
      expect(File('design_source/01_TILIK_Celebrate/tilik_celebrate.gif').existsSync(), isTrue);
      expect(File('assets/tilik/celebrate/tilik_celebrate.gif').existsSync(), isFalse);
    });
  });

  // -------------------------------------------------------------------------
  group("Home's banner plays one celebration once", () {
    const event = CelebrationEvent(
      kind: CelebrationKind.caseComplete,
      id: 'case:test:1',
      lead: Duration(seconds: 1),
      onHome: true,
    );

    testWidgets('waits for its lead, plays the frames in order, then goes away', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state));
      expect(find.byType(Image), findsNothing);

      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 900));
      expect(_visibleFrames(tester), [celebrateFrameAssets[0]], reason: 'still waiting for its lead time');

      await tester.pump(const Duration(milliseconds: 250)); // t = 1150: sliding in
      expect(find.text('Case closed! Great work!'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(4));

      await tester.pump(const Duration(milliseconds: 250)); // t = 1400: first frame
      expect(_visibleFrames(tester), [celebrateFrameAssets[0]]);
      await tester.pump(const Duration(milliseconds: 1000)); // t = 2400: third frame
      expect(_visibleFrames(tester), [celebrateFrameAssets[2]]);
      await tester.pump(const Duration(milliseconds: 700)); // t = 3100: last frame
      expect(_visibleFrames(tester), [celebrateFrameAssets[3]]);

      await tester.pump(const Duration(milliseconds: 1000)); // t = 4100: finished
      expect(find.byType(Image), findsNothing);
      expect(find.text('claimed'), findsOneWidget, reason: 'the card goes back to what it was');
      expect(state.celebrations.active, isNull);
    });

    testWidgets('a repeated request for the same event does not play it again', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.byType(Image), findsNWidgets(4), reason: 'it did play the first time');
      await _drain(tester);
      expect(find.byType(Image), findsNothing);

      expect(state.celebrations.enqueue([event]), 0);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(Image), findsNothing);
      // A rebuild of the whole screen does not bring it back either.
      await tester.pumpWidget(_bannerHarness(state));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('two celebrations in a row play one after the other, never together', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state));
      state.celebrations.enqueue([
        const CelebrationEvent(kind: CelebrationKind.chapterComplete, id: 'chapter:1', onHome: true),
        const CelebrationEvent(kind: CelebrationKind.levelUp, id: 'level:2', lead: celebrationGap, onHome: true),
      ]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('Chapter complete! Ready for the next one?'), findsOneWidget);
      expect(find.text('Level up! You\'re getting sharper.'), findsNothing);
      expect(find.byType(Image), findsNWidgets(4), reason: 'one set of frames, not two');

      await tester.pump(const Duration(milliseconds: 3000)); // first one is over, second waiting its gap
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Level up! You\'re getting sharper.'), findsOneWidget);
      expect(find.text('Chapter complete! Ready for the next one?'), findsNothing);
      await _drain(tester);
      expect(state.celebrations.active, isNull);
    });

    testWidgets('with reduced motion it shows one still frame and does not move', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state, reduce: true));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1010));
      expect(_visibleFrames(tester), [celebrateFrameAssets[3]]);
      expect(find.text('Case closed! Great work!'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 900));
      expect(_visibleFrames(tester), [celebrateFrameAssets[3]], reason: 'no frame animation');
      expect(find.descendant(of: find.byType(CelebrationBanner), matching: find.byType(Transform)), findsNothing);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.byType(Image), findsNothing);
      expect(state.celebrations.active, isNull);
    });

    testWidgets('the system "remove animations" setting does not cut the still picture short', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state, reduce: true));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 2800));
      expect(_visibleFrames(tester), [celebrateFrameAssets[3]], reason: 'still up 1.8 s after appearing');
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('if the pictures cannot be loaded, the drawn TILIK celebrates instead', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state, bundle: _FailingBundle()));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(TilikView), findsWidgets);
      expect(find.text('Case closed! Great work!'), findsOneWidget, reason: 'the caption is there either way');
      await _drain(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the caption is announced to screen readers', (tester) async {
      final state = await AppState.load();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_bannerHarness(state));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(find.bySemanticsLabel('Case closed! Great work!'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('it leaves a result screen event to the result screen', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state));
      state.celebrations.enqueue([const CelebrationEvent(kind: CelebrationKind.levelUp, id: 'in')]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.byType(Image), findsNothing);
      expect(state.celebrations.active?.id, 'in', reason: 'still there for its slot');
    });

    testWidgets('another screen on top drops it, and coming back does not replay it', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.byType(Image), findsWidgets);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
      await tester.pumpAndSettle();
      expect(state.celebrations.active, isNull);
      navigator.pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('leaving the screen stops it and it does not come back', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(_bannerHarness(state));
      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.byType(Image), findsWidgets);
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump();
      expect(state.celebrations.active, isNull);
      await tester.pumpWidget(_bannerHarness(state));
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(Image), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  group("TILIK's place on the screen", () {
    Widget slot(AppState state, {bool reduce = false}) => AppScope(
      state: state,
      child: MaterialApp(
        builder:
            (context, child) =>
                MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: child!),
        home: const Scaffold(body: Center(child: CelebrationSlot(width: 150))),
      ),
    );
    const event = CelebrationEvent(kind: CelebrationKind.chapterComplete, id: 'slot');

    testWidgets('calm, then cheering through the frames once, then calm again', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(slot(state));
      expect(_visibleFrames(tester), [celebrateFrameAssets[0]]);
      final size = tester.getSize(find.byType(CelebrationSlot));

      state.celebrations.enqueue([event]);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1400)); // third frame
      expect(_visibleFrames(tester), [celebrateFrameAssets[2]]);
      await tester.pump(const Duration(milliseconds: 500)); // fourth
      expect(_visibleFrames(tester), [celebrateFrameAssets[3]]);
      expect(tester.getSize(find.byType(CelebrationSlot)), size, reason: 'the layout never shifts');

      await _drain(tester);
      expect(state.celebrations.active, isNull);
      expect(_visibleFrames(tester), [celebrateFrameAssets[0]]);
    });

    testWidgets('below the fold it waits until the player scrolls to it', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: const [SizedBox(height: 700), CelebrationSlot(width: 150), SizedBox(height: 700)],
              ),
            ),
          ),
        ),
      );
      state.celebrations.enqueue([event.withLead(const Duration(seconds: 1))]);
      await _drain(tester);
      expect(state.celebrations.active?.id, 'slot', reason: 'nobody has seen it yet');

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await _start(tester);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(_visibleFrames(tester), [celebrateFrameAssets[2]], reason: 'cheering at once, with no lead');
      await _drain(tester);
      expect(state.celebrations.active, isNull);
    });

    testWidgets('with reduced motion it is one still, cheering picture throughout', (tester) async {
      final state = await AppState.load();
      await tester.pumpWidget(slot(state, reduce: true));
      expect(_visibleFrames(tester), [celebrateFrameAssets[3]]);
      state.celebrations.enqueue([event]);
      await _start(tester);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 400));
        expect(_visibleFrames(tester), [celebrateFrameAssets[3]]);
      }
      expect(state.celebrations.active, isNull);
    });
  });

  // -------------------------------------------------------------------------
  group('result screen', () {
    Future<AppState> pumpResult(
      WidgetTester tester, {
      required RewardSummary reward,
      CaseResult? result,
      AppState? state,
    }) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final s = state ?? await AppState.load();
      final c = allCases.first;
      await tester.pumpWidget(
        AppScope(
          state: s,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: ResultScreen(scamCase: c, result: result ?? _result(), reward: reward, foundOrder: const []),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return s;
    }

    testWidgets('a correct case celebrates', (tester) async {
      final s = await pumpResult(tester, reward: _reward(), result: _result(score: 60));
      expect(s.celebrations.active?.kind, CelebrationKind.caseComplete);
      expect(find.byType(CelebrationSlot), findsOneWidget);
      await _drain(tester);
    });

    testWidgets('a high score celebrates more strongly', (tester) async {
      final s = await pumpResult(tester, reward: _reward(), result: _result(score: 95));
      expect(s.celebrations.active?.kind, CelebrationKind.highScore);
      await _drain(tester);
    });

    testWidgets('a wrong verdict does not celebrate', (tester) async {
      final s = await pumpResult(tester, reward: _reward(), result: _result(verdict: false));
      expect(s.celebrations.active, isNull);
      expect(find.byType(CelebrationSlot), findsNothing);
      expect(find.byType(TilikView), findsOneWidget, reason: 'the drawn TILIK reacts as before');
      await _drain(tester);
    });

    testWidgets('a right verdict with an unsafe action is not cheered', (tester) async {
      final s = await pumpResult(tester, reward: _reward(), result: _result(action: _badAction));
      expect(s.celebrations.active, isNull);
      expect(find.byType(CelebrationSlot), findsNothing);
      await _drain(tester);
    });

    testWidgets('a new achievement celebrates as an achievement', (tester) async {
      final s = await pumpResult(tester, reward: _reward(achievements: [Achievement.perfect]));
      expect(s.celebrations.active?.kind, CelebrationKind.achievement);
      expect(s.celebrations.active?.id, 'achievement:perfect');
      await _drain(tester);
    });

    testWidgets('a level-up celebrates as a level-up, ahead of the daily challenge', (tester) async {
      final s = await pumpResult(tester, reward: _reward(level: true, mission: true));
      expect(s.celebrations.active?.kind, CelebrationKind.levelUp);
      expect(s.celebrations.waiting, 0);
      await _drain(tester);
    });

    testWidgets('finishing a chapter beats everything and a level-up follows it', (tester) async {
      const ch = Chapter(number: 1, title: Lx.empty, summary: Lx.empty, caseIds: []);
      final s = await pumpResult(
        tester,
        reward: _reward(level: true, achievements: [Achievement.perfect], chapter: ch),
      );
      expect(s.celebrations.active?.kind, CelebrationKind.chapterComplete);
      expect(s.celebrations.waiting, 1);
      await _drain(tester);
      expect(s.celebrations.active, isNull);
    });

    testWidgets('the daily challenge celebrates when it is completed', (tester) async {
      final s = await pumpResult(tester, reward: _reward(mission: true), result: _result(verdict: false));
      expect(s.celebrations.active?.kind, CelebrationKind.dailyChallenge);
      expect(find.text('Daily challenge done!'), findsOneWidget);
      await _drain(tester);
    });

    testWidgets('closing the result drops what is still waiting', (tester) async {
      const ch = Chapter(number: 1, title: Lx.empty, summary: Lx.empty, caseIds: []);
      final s = await pumpResult(tester, reward: _reward(level: true, chapter: ch));
      expect(s.celebrations.waiting, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(s.celebrations.active, isNull);
      expect(s.celebrations.waiting, 0);
    });

    testWidgets('showing the same result again does not celebrate it twice', (tester) async {
      final s = await pumpResult(tester, reward: _reward(level: true));
      await _drain(tester);
      expect(s.celebrations.active, isNull);
      // Take the screen away completely, then open it again: a fresh trigger asks again.
      await tester.pumpWidget(const SizedBox());
      await pumpResult(tester, reward: _reward(level: true), state: s);
      await tester.pump(const Duration(seconds: 3));
      expect(s.celebrations.active, isNull);
      expect(_visibleFrames(tester), [celebrateFrameAssets[0]], reason: 'TILIK rests; no second cheer');
    });
  });

  // -------------------------------------------------------------------------
  group('claiming the daily reward on Home', () {
    Future<AppState> pumpHome(WidgetTester tester, {required int xp}) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'lang': 'en',
        'onboarded': true,
        'xp': xp,
        'missionDate': dateKey(DateTime.now()),
        'missionProgress': 3,
        'missionClaimed': false,
      });
      final state = await AppState.load();
      await tester.pumpWidget(ScamHunterApp(state: state));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      return state;
    }

    testWidgets('a reward that raises the level celebrates the level-up', (tester) async {
      final state = await pumpHome(tester, xp: 80);
      expect(state.level, 1);
      final claim = find.byIcon(Icons.redeem_outlined);
      await tester.scrollUntilVisible(claim, 120, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(claim);
      await tester.pump();
      expect(state.level, 2);
      expect(state.celebrations.active?.kind, CelebrationKind.levelUp);
      await _start(tester);
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text("Level up! You're getting sharper."), findsOneWidget);
      expect(find.descendant(of: find.byType(CelebrationBanner), matching: find.byType(Image)), findsNWidgets(4));
      await _drain(tester);
      expect(find.text("Level up! You're getting sharper."), findsNothing);
      expect(state.celebrations.active, isNull);
    });

    for (final reduce in [false, true]) {
      testWidgets('on a short screen the whole cheer is scrolled into view (reduced motion: $reduce)', (tester) async {
        final state = await pumpHome(tester, xp: 80);
        tester.view.physicalSize = const Size(1080, 1700);
        state.setReduceMotion(reduce);
        await tester.pumpAndSettle();
        // Scroll so that the claim button is only just on screen.
        final claim = find.byIcon(Icons.redeem_outlined);
        await tester.dragUntilVisible(claim, find.byType(ListView).first, const Offset(0, -120));
        await Scrollable.ensureVisible(tester.element(claim), alignment: 1);
        await tester.pumpAndSettle();
        await tester.tap(claim);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        final banner = tester.getRect(find.byType(CelebrationBanner));
        final list = tester.getRect(
          find.ancestor(of: find.byType(CelebrationBanner), matching: find.byType(Scrollable)).first,
        );
        expect(banner.bottom, lessThanOrEqualTo(list.bottom + 0.5));
        expect(tester.takeException(), isNull);
        await _drain(tester);
      });
    }

    testWidgets('a reward that does not raise the level does not celebrate', (tester) async {
      final state = await pumpHome(tester, xp: 0);
      final claim = find.byIcon(Icons.redeem_outlined);
      await tester.scrollUntilVisible(claim, 120, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(claim);
      await tester.pump();
      expect(state.level, 1);
      expect(state.celebrations.active, isNull);
    });
  });
}

/// An empty bilingual text for building test chapters.
abstract final class Lx {
  static const empty = L('', '');
}
