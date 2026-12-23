import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/app.dart';
import 'package:scam_hunter/audio/sound.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/mascot/celebration.dart';
import 'package:scam_hunter/mascot/home_greeting.dart';
import 'package:scam_hunter/mascot/mascot_reactions.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';
import 'package:scam_hunter/mascot/tilik_expression.dart';
import 'package:scam_hunter/mascot/tilik_view.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:scam_hunter/ui/speech_bubble.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _dir = 'assets/tilik/greeting/tilik_greeting_';
const _static = '${_dir}static.png';

/// What the player sees: up, three waves, down.
const _waveOrder = [
  _static,
  '${_dir}02.png',
  '${_dir}03.png',
  '${_dir}02.png',
  '${_dir}03.png',
  '${_dir}02.png',
  '${_dir}03.png',
  '${_dir}04.png',
];

const _ms = Duration(milliseconds: 1);

class _FailingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) =>
      key.startsWith(_dir) ? Future<ByteData>.error(FlutterError('no asset: $key')) : rootBundle.load(key);
}

/// Records the voice lines a screen asks for.
class _Recorder implements AudioBackend {
  final List<(TilikVoice, Lang)> voices = [];
  @override
  Future<void> init() async {}
  @override
  void sfx(Sfx sfx, double volume) {}
  @override
  Future<void> voice(TilikVoice line, Lang lang, double volume) async => voices.add((line, lang));
  @override
  Future<void> playMusic(MusicScene scene, double volume) async {}
  @override
  void setMusicVolume(double volume) {}
  @override
  Future<void> stopMusic({required bool immediately}) async {}
  @override
  void sting(double volume) {}
}

Widget _bare(Widget child, {bool reduce = false, AssetBundle? bundle}) => MaterialApp(
  builder: (context, child) {
    final w = MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: child!);
    return bundle == null ? w : DefaultAssetBundle(bundle: bundle, child: w);
  },
  home: Scaffold(body: Center(child: child)),
);

String _assetOf(Image image) => ((image.image as ResizeImage).imageProvider as AssetImage).assetName;

/// The pictures of the TILIK beside the greeting that are in the tree.
List<String> _loaded(WidgetTester tester) => [
  for (final i in tester.widgetList<Image>(
    find.descendant(of: find.byType(TilikAnimated), matching: find.byType(Image)),
  ))
    _assetOf(i),
];

/// The one picture that can be seen right now.
String _visible(WidgetTester tester) =>
    [
      for (final o in tester.widgetList<Opacity>(
        find.descendant(of: find.byType(TilikAnimated), matching: find.byType(Opacity)),
      ))
        if (o.opacity == 1) _assetOf(o.child! as Image),
    ].single;

TilikAnimationState _state(WidgetTester tester) =>
    tester
        .widget<TilikAnimated>(
          find.descendant(
            of: find.byType(HomeGreeting, skipOffstage: false),
            matching: find.byType(TilikAnimated, skipOffstage: false),
            skipOffstage: false,
          ),
        )
        .state;

/// The line in the bubble (the newest one while two are cross-fading).
String _said(WidgetTester tester) =>
    tester
        .widgetList<SpeechBubble>(find.descendant(of: find.byType(HomeGreeting), matching: find.byType(SpeechBubble)))
        .last
        .text;

const _en = {
  'hello': 'Hey, Investigator!',
  'welcome': 'Welcome to Scam Hunter!',
  'rest': "Let's investigate today's case!",
  'back': "Hey, Investigator! Ready for today's case?",
};
const _bm = {
  'hello': 'Hai, Penyiasat!',
  'welcome': 'Selamat datang ke Scam Hunter!',
  'rest': 'Jom siasat kes hari ini!',
  'back': 'Hai, Penyiasat! Sedia untuk kes hari ini?',
};

Map<String, Object> _player({String lang = 'en', bool returning = false, Map<String, Object> extra = const {}}) => {
  'lang': lang,
  'onboarded': true,
  'name': 'Aina',
  if (returning)
    'progress': jsonEncode({
      'parcel_01': {'b': 80, 's': 2, 'c': true, 'a': 1},
    }),
  ...extra,
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the greeting asset', () {
    test('plays once: a short wait, then three waves at the pack\'s 180 ms per picture', () {
      const s = tilikGreetingSprite;
      expect([for (final i in s.sequence) s.frames[i]], _waveOrder);
      expect(s.frames.toSet(), hasLength(4));
      expect(s.frameDuration, const Duration(milliseconds: 180));
      expect(s.loops, isFalse);
      expect(s.duration, s.lead + const Duration(milliseconds: 180 * 8));
      expect(s.frames[s.still], _static);
      expect([s.stepAt(0), s.stepAt(1)], [0, 7]);
    });

    testWidgets('every picture is bundled, transparent and the same size', (tester) async {
      for (final f in tilikGreetingSprite.frames) {
        final b = (await rootBundle.load(f)).buffer.asByteData();
        expect(b.getUint32(16), tilikGreetingSprite.size.width, reason: f);
        expect(b.getUint32(20), tilikGreetingSprite.size.height, reason: f);
        expect(b.getUint8(25), 6, reason: '$f has an alpha channel');
      }
    });
  });

  group('TilikAnimated greeting', () {
    testWidgets('shows the pictures in order, once, then stops on the last and says so', (tester) async {
      var finished = 0;
      Widget tilik() =>
          _bare(TilikAnimated(state: TilikAnimationState.greeting, height: 120, onFinished: () => finished++));
      await tester.pumpWidget(tilik());
      expect(_visible(tester), _static);
      await tester.pump(tilikGreetingSprite.lead + _ms * 90);
      final seen = <String>[];
      for (var i = 0; i < 8; i++) {
        seen.add(_visible(tester));
        // A rebuild in the middle must not start it again.
        await tester.pumpWidget(tilik());
        await tester.pump(tilikGreetingSprite.frameDuration);
      }
      expect(seen, _waveOrder);
      expect(finished, 1);
      for (var i = 0; i < 10; i++) {
        await tester.pumpWidget(tilik());
        await tester.pump(const Duration(milliseconds: 300));
        expect(_visible(tester), '${_dir}04.png');
      }
      expect(finished, 1);
      expect(tester.binding.transientCallbackCount, 0, reason: 'nothing keeps running');
    });

    testWidgets('greeting and idle share one clock', (tester) async {
      await tester.pumpWidget(_bare(const TilikAnimated(state: TilikAnimationState.greeting, height: 120)));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.binding.transientCallbackCount, 1);
      final before = tester.state(find.byType(TilikAnimated));
      await tester.pumpWidget(_bare(const TilikAnimated(height: 120)));
      expect(tester.state(find.byType(TilikAnimated)), same(before));
      expect(_visible(tester), 'assets/tilik/idle/tilik_idle_static.png', reason: 'idle starts from its first picture');
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.binding.transientCallbackCount, 1);
      expect(_visible(tester), 'assets/tilik/idle/tilik_idle_02.png');
    });

    testWidgets('with reduced motion it is the static picture, with no clock', (tester) async {
      var finished = 0;
      await tester.pumpWidget(
        _bare(
          TilikAnimated(state: TilikAnimationState.greeting, height: 120, onFinished: () => finished++),
          reduce: true,
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(_loaded(tester), [_static]);
      expect(tester.binding.transientCallbackCount, 0);
      expect(finished, 0);
    });

    testWidgets('if the pictures cannot be loaded, the drawn TILIK stands in at the same size', (tester) async {
      await tester.pumpWidget(
        _bare(const TilikAnimated(state: TilikAnimationState.greeting, height: 120), bundle: _FailingBundle()),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.widgetList<TilikView>(find.byType(TilikView)).first.expression, TilikExpression.happy);
      expect(tester.getSize(find.byType(TilikAnimated)), const Size(120, 120));
      expect(tester.takeException(), isNull);
    });
  });

  group('TILIK greets on Home', () {
    late _Recorder audio;

    setUp(() async {
      audio = _Recorder();
      Sound.instance = GameAudio(audio);
      await Sound.instance.init();
    });
    tearDown(() => Sound.instance = GameAudio(_Recorder()));

    /// Starts the app and stops at the first frame of Home.
    Future<AppState> open(
      WidgetTester tester, {
      String lang = 'en',
      bool returning = false,
      Map<String, Object> extra = const {},
      Size size = const Size(411, 914),
      double textScale = 1,
    }) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = size * 2;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      SharedPreferences.setMockInitialValues(_player(lang: lang, returning: returning, extra: extra));
      final state = await AppState.load();
      await tester.pumpWidget(ScamHunterApp(key: UniqueKey(), state: state));
      for (var i = 0; i < 60 && find.byType(HomeGreeting).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(HomeGreeting), findsOneWidget);
      return state;
    }

    Future<void> wait(WidgetTester tester, int ms) async {
      for (var t = 0; t < ms; t += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> tab(WidgetTester tester, String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await wait(tester, 400);
    }

    final wave = tilikGreetingSprite.duration.inMilliseconds;

    void expectAtRest(WidgetTester tester, {String? reason}) {
      expect(_state(tester), TilikAnimationState.idle, reason: reason);
      expect(_said(tester), _en['rest'], reason: reason);
    }

    for (final (lang, line) in [('en', _en), ('ms', _bm)]) {
      testWidgets('a new player ($lang): hello with the wave, a welcome, then the case, while TILIK rests', (
        tester,
      ) async {
        await open(tester, lang: lang);
        expect(_state(tester), TilikAnimationState.greeting);
        expect(_said(tester), line['hello']);
        await wait(tester, wave - 200);
        expect(_state(tester), TilikAnimationState.greeting);
        expect(_said(tester), line['hello']);
        await wait(tester, 400);
        expect(_state(tester), TilikAnimationState.idle, reason: 'the wave is over');
        expect(_said(tester), line['welcome']);
        await wait(tester, 2000);
        expect(_said(tester), line['rest']);
        await wait(tester, 10000);
        expect(_state(tester), TilikAnimationState.idle);
        expect(_said(tester), line['rest'], reason: 'the last line stays');
      });

      testWidgets('a returning player ($lang): ready for today\'s case?', (tester) async {
        await open(tester, lang: lang, returning: true);
        expect(_said(tester), line['back']);
        await wait(tester, wave + 200);
        expect(_state(tester), TilikAnimationState.idle);
        expect(_said(tester), line['back'], reason: 'long enough to read');
        await wait(tester, 1500);
        expect(_said(tester), line['rest']);
      });
    }

    testWidgets('changing the language changes the bubble, without a new hello', (tester) async {
      final state = await open(tester);
      await wait(tester, 5000);
      state.setLang(Lang.ms);
      await wait(tester, 300);
      expect(_said(tester), _bm['rest']);
      expect(_state(tester), TilikAnimationState.idle);
    });

    testWidgets('rebuilding Home does not wave again', (tester) async {
      final state = await open(tester);
      // During the hello...
      await wait(tester, 900);
      final picture = _visible(tester);
      state.setName('Badrul');
      await tester.pump();
      expect(_visible(tester), picture, reason: 'the wave carries on where it was');
      await wait(tester, 4000);
      // ...and after it.
      for (final name in ['Chong', 'Devi', 'Ela']) {
        state.setName(name);
        await wait(tester, 200);
        expectAtRest(tester, reason: name);
      }
      expect(audio.voices, hasLength(1));
    });

    testWidgets('switching tabs never starts it again, even when Home is left in the middle of it', (tester) async {
      await open(tester);
      await wait(tester, 700);
      expect(_state(tester), TilikAnimationState.greeting);
      await tab(tester, 'Cases');
      await tab(tester, 'Home');
      expectAtRest(tester, reason: 'left during the wave');
      for (final t in ['Learn', 'Home', 'Profile', 'Home']) {
        await tab(tester, t);
      }
      expectAtRest(tester);
      expect(audio.voices, isEmpty, reason: 'a hello that was cut short stays silent');
    });

    testWidgets('scrolling away and back does not start it again', (tester) async {
      await open(tester, returning: true, size: const Size(360, 640));
      await wait(tester, 4000);
      await tester.drag(find.byType(ListView).first, const Offset(0, -2500));
      await wait(tester, 400);
      expect(find.byType(HomeGreeting), findsNothing, reason: 'far off screen, so it is not kept');
      await tester.drag(find.byType(ListView).first, const Offset(0, 2500));
      await wait(tester, 400);
      expectAtRest(tester);
    });

    testWidgets('a new app session has its own hello', (tester) async {
      final first = await open(tester);
      expect(first.takeHomeGreeting(), isFalse, reason: 'already used by Home');
      await wait(tester, 5000);
      expectAtRest(tester);
      await open(tester);
      expect(_state(tester), TilikAnimationState.greeting);
      await wait(tester, 5000);
    });

    testWidgets('a celebration ends the hello at once and keeps TILIK still while it plays', (tester) async {
      final state = await open(tester);
      await wait(tester, 700);
      expect(_state(tester), TilikAnimationState.greeting);
      state.celebrations.enqueue([
        const CelebrationEvent(kind: CelebrationKind.levelUp, id: 'level:test', onHome: true),
      ]);
      await wait(tester, 300);
      expectAtRest(tester);
      Element tilik() => find.byType(TilikAnimated).evaluate().single;
      expect(TickerMode.of(tilik()), isFalse);
      expect(state.celebrations.active, isNotNull, reason: 'the hello did not touch the celebration');
      state.celebrations.cancel();
      await wait(tester, 5000);
      expect(TickerMode.of(tilik()), isTrue);
      expectAtRest(tester, reason: 'no late hello after the celebration');
      expect(audio.voices, isEmpty);
    });

    testWidgets('reduced motion: the static greeting picture, and the lines without a transition', (tester) async {
      await open(tester, extra: {'reduceMotion': true});
      expect(_loaded(tester), [_static]);
      expect(_said(tester), _en['hello']);
      await wait(tester, wave + 100);
      expect(_said(tester), _en['welcome']);
      expect(
        find.descendant(of: find.byType(AnimatedSwitcher), matching: find.text(_en['hello']!)),
        findsNothing,
        reason: 'swapped at once',
      );
      await wait(tester, 2100);
      expect(_said(tester), _en['rest']);
      expect(_loaded(tester), [_static], reason: 'and TILIK never moves');
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('the voice line plays once, with the caption it belongs to', (tester) async {
      await open(tester, lang: 'ms');
      await wait(tester, 3500);
      expect(audio.voices, isEmpty);
      await wait(tester, 6000);
      expect(audio.voices, [(TilikVoice.letsInvestigate, Lang.ms)]);
    });

    for (final (what, extra) in [
      ('voice off', {'voice': false}),
      ('volume at zero', {'volume': 0.0}),
    ]) {
      testWidgets('$what: silent, and every caption is still there', (tester) async {
        await open(tester, extra: extra);
        expect(_said(tester), _en['hello']);
        await wait(tester, wave + 200);
        expect(_said(tester), _en['welcome']);
        await wait(tester, 2100);
        expect(_said(tester), _en['rest']);
        expect(audio.voices, isEmpty);
      });
    }

    for (final reduce in [false, true]) {
      testWidgets('his pictures are fetched during the splash (reduced motion: $reduce)', (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(411, 914) * 2;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues(_player(extra: {'reduceMotion': reduce}));
        final state = await AppState.load();
        imageCache.clear();
        imageCache.clearLiveImages();
        await tester.pumpWidget(ScamHunterApp(state: state));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(HomeGreeting), findsNothing, reason: 'still on the splash');
        final width = tilikDecodeWidth(HomeGreeting.heightFor(const Size(411, 914)), 2, tilikGreetingSprite.size);
        final fetched = <String>[];
        for (final f in tilikGreetingSprite.frames) {
          final key = await ResizeImage(AssetImage(f), width: width).obtainKey(ImageConfiguration.empty);
          if (imageCache.statusForKey(key).tracked) fetched.add(f);
        }
        expect(fetched, reduce ? [_static] : tilikGreetingSprite.frames);
        await wait(tester, 6000);
      });
    }

    testWidgets('screen readers get TILIK and all his lines at once', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await wait(tester, 600); // the page has arrived; still waving
      expect(find.bySemanticsLabel('TILIK waves hello'), findsOneWidget);
      final all = 'TILIK: ${_en['hello']} ${_en['welcome']} ${_en['rest']}';
      expect(find.bySemanticsLabel(all), findsOneWidget);
      await wait(tester, 5000);
      expect(find.bySemanticsLabel('TILIK stands calmly'), findsOneWidget);
      expect(find.bySemanticsLabel(all), findsOneWidget);
      handle.dispose();
    });

    for (final lang in ['ms', 'en']) {
      for (final (size, scale) in [
        (const Size(320, 568), 1.0),
        (const Size(360, 640), 1.3),
        (const Size(411, 914), 1.0),
        (const Size(411, 914), 2.0),
        (const Size(800, 1280), 1.0),
        (const Size(914, 411), 1.0),
      ]) {
        testWidgets('fits ${size.width.toInt()}x${size.height.toInt()} at text x$scale ($lang), and nothing moves', (
          tester,
        ) async {
          await open(tester, lang: lang, size: size, textScale: scale, extra: {'name': 'Muhammad Aiman'});
          await wait(tester, 600); // the page has arrived; still the first line
          Rect box(String type) => tester.getRect(
            find.byWidgetPredicate((w) => w.runtimeType.toString() == type, skipOffstage: false).first,
          );
          final greeting = box('HomeGreeting');
          final level = box('_LevelBlock');
          expect(tester.takeException(), isNull);
          expect(greeting.top, greaterThanOrEqualTo(box('LargeTitle').bottom - 0.01), reason: 'below the title');
          expect(level.top, greaterThanOrEqualTo(greeting.bottom), reason: 'above level, XP and coins');
          expect(greeting.left, greaterThanOrEqualTo(0));
          expect(greeting.right, lessThanOrEqualTo(size.width));
          final tilik = tester.getSize(
            find.descendant(of: find.byType(HomeGreeting), matching: find.byType(TilikAnimated)),
          );
          expect(tilik.height, inInclusiveRange(92, 128));
          for (var i = 0; i < 5; i++) {
            await wait(tester, 1000);
            expect(box('_LevelBlock'), level, reason: 'a new line must not push the page');
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
