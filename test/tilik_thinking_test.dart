import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/audio/sound.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/gen/app_localizations.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/mascot/mascot_controller.dart';
import 'package:scam_hunter/mascot/mascot_reactions.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';
import 'package:scam_hunter/mascot/tilik_companion.dart';
import 'package:scam_hunter/mascot/tilik_expression.dart';
import 'package:scam_hunter/mascot/tilik_view.dart';
import 'package:scam_hunter/models/case_model.dart';
import 'package:scam_hunter/screens/briefing_screen.dart';
import 'package:scam_hunter/screens/investigation_screen.dart';
import 'package:scam_hunter/state/app_scope.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:scam_hunter/ui/theme.dart';
import 'package:scam_hunter/widgets/evidence.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _dir = 'assets/tilik/thinking/tilik_thinking_';
const _static = '${_dir}static.png';

/// The pack's order, 01 to 06, by the file each frame is shown from.
const _packOrder = ['${_dir}01.png', '${_dir}02.png', _static, '${_dir}04.png', '${_dir}05.png', '${_dir}06.png'];

/// What TILIK says over each kind of evidence, in the wording of the brief.
const _lines = {
  EvidenceKind.sms: ('Cuba baca dengan teliti.', 'Read it carefully.'),
  EvidenceKind.chat: ('Apa yang kamu perasan?', 'What do you notice?'),
  EvidenceKind.call: ('Hmm... mari kita periksa.', 'Hmm... let\'s take a closer look.'),
  EvidenceKind.email: ('Setiap bukti perlu diperiksa.', 'Every piece of evidence matters.'),
  EvidenceKind.website: ('Jangan terburu-buru membuat keputusan.', 'Don\'t rush your decision.'),
};
const _invite = 'Let\'s investigate! Tap what looks doubtful.';

final _play = tilikThinkingSprite.duration.inMilliseconds;

/// Records what the screen asks the player to hear.
class _Recorder implements AudioBackend {
  final List<Sfx> played = [];
  final List<double> volumes = [];
  final List<TilikVoice> voices = [];
  int of(Sfx s) => played.where((p) => p == s).length;

  @override
  Future<void> init() async {}
  @override
  void sfx(Sfx sfx, double volume) {
    played.add(sfx);
    if (sfx == Sfx.think) volumes.add(volume);
  }

  @override
  Future<void> voice(TilikVoice line, Lang lang, double volume) async => voices.add(line);
  @override
  Future<void> playMusic(MusicScene scene, double volume) async {}
  @override
  void setMusicVolume(double volume) {}
  @override
  Future<void> stopMusic({required bool immediately}) async {}
  @override
  void sting(double volume) {}
}

Widget _app(Widget home, AppState state, {bool reduce = false, bool ticking = true}) => AppScope(
  state: state,
  child: MaterialApp(
    theme: buildTheme(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: Locale(state.lang.code),
    builder:
        (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: TickerMode(enabled: ticking, child: child!),
        ),
    home: home,
  ),
);

Future<AppState> _load({String lang = 'en', Map<String, Object> extra = const {}}) {
  SharedPreferences.setMockInitialValues({'lang': lang, 'onboarded': true, 'name': 'Aina', ...extra});
  return AppState.load();
}

Future<void> _wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 20) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

String _assetOf(Image image) => ((image.image as ResizeImage).imageProvider as AssetImage).assetName;

/// The figure on show: the newest one while two cross-fade.
Finder get _figure => find.byType(TilikAnimated);

TilikAnimationState? _state(WidgetTester tester) {
  final found = tester.widgetList<TilikAnimated>(_figure);
  return found.isEmpty ? null : found.last.state;
}

/// The one picture that can be seen right now.
String _picture(WidgetTester tester) => _assetOf(
  tester
          .widgetList<Opacity>(find.descendant(of: _figure.last, matching: find.byType(Opacity)))
          .singleWhere((o) => o.opacity == 1)
          .child!
      as Image,
);

void main() {
  late _Recorder audio;

  // Real letter widths: the layout checks mean nothing with the test font.
  setUpAll(() async {
    for (final f in json.decode(await rootBundle.loadString('FontManifest.json')) as List) {
      final loader = FontLoader(f['family'] as String);
      for (final a in f['fonts'] as List) {
        loader.addFont(rootBundle.load(a['asset'] as String));
      }
      await loader.load();
    }
  });

  setUp(() async {
    audio = _Recorder();
    Sound.instance = GameAudio(audio);
    await Sound.instance.init();
    SharedPreferences.setMockInitialValues({'lang': 'en'});
  });
  tearDown(() => Sound.instance = GameAudio(_Recorder()));

  group('the thinking asset', () {
    test('plays the pack once, in its own order and timing', () {
      expect([for (final i in tilikThinkingSprite.sequence) tilikThinkingSprite.frames[i]], _packOrder);
      expect(tilikThinkingSprite.frameDuration, const Duration(milliseconds: 220));
      expect(tilikThinkingSprite.duration, const Duration(milliseconds: 1320));
      expect(tilikThinkingSprite.loops, isFalse);
      expect(tilikThinkingSprite.frames[tilikThinkingSprite.still], _static);
      expect(tilikSprites[TilikAnimationState.thinking], same(tilikThinkingSprite));
    });

    testWidgets('every picture is bundled, transparent and the same size', (tester) async {
      for (final path in tilikThinkingSprite.frames) {
        await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec((await rootBundle.load(path)).buffer.asUint8List());
          final image = (await codec.getNextFrame()).image;
          expect(Size(image.width.toDouble(), image.height.toDouble()), tilikThinkingSprite.size, reason: path);
          final px = (await image.toByteData())!;
          expect(px.getUint8(3), 0, reason: '$path has a clear corner');
          expect(px.getUint8((image.height ~/ 2 * image.width + image.width ~/ 2) * 4 + 3), 255, reason: path);
        });
      }
    });

    testWidgets('each picture is shown for 220 ms, then the end is reported once', (tester) async {
      var finished = 0;
      await tester.pumpWidget(
        _app(
          Center(child: TilikAnimated(state: TilikAnimationState.thinking, height: 100, onFinished: () => finished++)),
          await _load(),
        ),
      );
      final seen = <String>[_picture(tester)];
      await tester.pump(const Duration(milliseconds: 110));
      for (var i = 1; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 220));
        seen.add(_picture(tester));
      }
      expect(seen, _packOrder);
      expect(finished, 0);
      await tester.pump(const Duration(milliseconds: 220));
      expect(finished, 1);
      await tester.pump(const Duration(seconds: 5));
      expect(finished, 1);
      expect(_picture(tester), _packOrder.last, reason: 'it does not loop');
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('reduced motion shows only the static picture, with the same label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Center(child: TilikAnimated(state: TilikAnimationState.thinking, height: 100)),
          await _load(),
          reduce: true,
        ),
      );
      expect([for (final i in tester.widgetList<Image>(find.byType(Image))) _assetOf(i)], [_static]);
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.bySemanticsLabel('TILIK is thinking'), findsOneWidget);
      handle.dispose();
    });
  });

  group('what TILIK says', () {
    test('is the brief\'s five lines in both languages, one per kind of evidence', () {
      final options = mascotReactions[GameEvent.evidenceOpened]!;
      expect(options.length, EvidenceKind.values.length);
      for (final kind in EvidenceKind.values) {
        final r = MascotController().onEvidence(kind);
        expect((r.line.ms, r.line.en), _lines[kind], reason: '$kind');
        expect(r.isThinking, isTrue);
      }
    });

    test('depends only on the kind of evidence, never on whether it is genuine', () {
      final byKind = <EvidenceKind, Set<L>>{};
      final verdicts = <EvidenceKind, Set<bool>>{};
      for (final c in allCases) {
        for (final a in c.artifacts) {
          (byKind[a.kind] ??= {}).add(MascotController().onEvidence(a.kind).line);
          (verdicts[a.kind] ??= {}).add(c.isScam);
        }
      }
      expect(byKind.keys.toSet(), EvidenceKind.values.toSet(), reason: 'the cases use every kind');
      for (final kind in byKind.keys) {
        expect(byKind[kind]!.length, 1, reason: '$kind');
      }
      expect(verdicts[EvidenceKind.sms], {true, false}, reason: 'same line over a real and a fake one');
      final telling = RegExp(
        r'scam|tipu|palsu|fake|genuine|tulen|\bsah\b|legit|selamat|safe|bahaya|danger|curiga|suspicious',
        caseSensitive: false,
      );
      for (final (ms, en) in _lines.values) {
        expect(telling.hasMatch('$ms $en'), isFalse, reason: en);
      }
    });
  });

  group('TILIK beside the evidence', () {
    Widget companion(MascotController c, {bool collapsed = false, VoidCallback? onSettled}) => Scaffold(
      body: Center(child: TilikCompanion(controller: c, collapsed: collapsed, onToggle: () {}, onSettled: onSettled)),
    );

    testWidgets('idle, thinking once, idle again; his words stay', (tester) async {
      final c = MascotController();
      var settled = 0;
      await tester.pumpWidget(_app(companion(c, onSettled: () => settled++), await _load()));
      expect(_state(tester), TilikAnimationState.idle);

      c.onEvidence(EvidenceKind.sms);
      await _wait(tester, 40);
      expect(_state(tester), TilikAnimationState.thinking);
      expect(find.text('Read it carefully.'), findsOneWidget);
      await _wait(tester, _play - 100);
      expect(_state(tester), TilikAnimationState.thinking);
      await _wait(tester, 300);
      expect(_state(tester), TilikAnimationState.idle);
      expect(find.text('Read it carefully.'), findsOneWidget);
      expect(settled, 0, reason: 'the line still has time to be read');
      await _wait(tester, 6000);
      expect(settled, 1);
      expect(_state(tester), TilikAnimationState.idle, reason: 'it does not loop');
    });

    testWidgets('he is never see-through while one picture replaces another', (tester) async {
      final c = MascotController();
      await tester.pumpWidget(_app(companion(c), await _load()));
      // Only his own fades; the page has one too, and it is always solid.
      final fades = find.descendant(
        of: find.byType(TilikCompanion),
        matching: find.ancestor(of: _figure, matching: find.byType(FadeTransition)),
      );
      var switching = 0;
      c.onEvidence(EvidenceKind.sms);
      for (var t = 0; t < _play + 400; t += 15) {
        await tester.pump(const Duration(milliseconds: 15));
        final opacities = tester.widgetList<FadeTransition>(fades).map((f) => f.opacity.value).toList();
        if (tester.widgetList(_figure).length > 1) {
          switching++;
          expect(opacities.reduce(max), greaterThan(0.99), reason: 'at $t ms: $opacities');
        }
      }
      expect(switching, greaterThan(10), reason: 'into thinking and back out');
    });

    testWidgets('one soft chime as the magnifier comes up, not one per picture', (tester) async {
      final c = MascotController();
      await tester.pumpWidget(_app(companion(c), await _load()));
      c.onEvidence(EvidenceKind.email);
      await _wait(tester, 400);
      expect(audio.of(Sfx.think), 0);
      await _wait(tester, 100);
      expect(audio.of(Sfx.think), 1);
      expect(_picture(tester), _static, reason: 'the picture with the magnifier at his eye');
      await _wait(tester, 5000);
      expect(audio.played, [Sfx.think]);
      expect(audio.voices, isEmpty);
    });

    testWidgets('the chime follows the sound and volume settings; the line is always there', (tester) async {
      final c = MascotController();
      Sound.instance.configure(sfx: false);
      await tester.pumpWidget(_app(companion(c), await _load()));
      c.onEvidence(EvidenceKind.chat);
      await _wait(tester, 3000);
      expect(audio.played, isEmpty);
      expect(find.text('What do you notice?'), findsOneWidget);

      Sound.instance.configure(sfx: true, volume: 0.5);
      c.onEvidence(EvidenceKind.call);
      await _wait(tester, 3000);
      Sound.instance.configure(volume: 1);
      c.onEvidence(EvidenceKind.email);
      await _wait(tester, 3000);
      expect(audio.volumes.length, 2);
      expect(audio.volumes.first, closeTo(audio.volumes.last / 2, 0.001));
    });

    testWidgets('any other reaction interrupts thinking at once', (tester) async {
      for (final event in [GameEvent.clueFound, GameEvent.decoySelected, GameEvent.hintUsed]) {
        final c = MascotController();
        await tester.pumpWidget(_app(companion(c), await _load()));
        c.onEvidence(EvidenceKind.sms);
        await _wait(tester, 300);
        expect(_state(tester), TilikAnimationState.thinking);
        final said = c.onEvent(event);
        await _wait(tester, 300);
        expect(find.byType(TilikAnimated), findsNothing, reason: '$event');
        expect(tester.widget<TilikView>(find.byType(TilikView)).expression, said.expression);
        expect(find.text(said.line.en), findsOneWidget);
        expect(audio.of(Sfx.think), 0, reason: 'the chime went with the thinking');
        await _wait(tester, 3000);
        expect(_state(tester), TilikAnimationState.idle, reason: 'and he does not go back to thinking');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('thinking waits for another reaction to finish instead of cutting it short', (tester) async {
      final c = MascotController();
      await tester.pumpWidget(_app(companion(c), await _load()));
      final clue = c.onEvent(GameEvent.clueFound);
      await _wait(tester, 600);
      c.onEvidence(EvidenceKind.website);
      await _wait(tester, 1000);
      expect(tester.widget<TilikView>(find.byType(TilikView)).expression, clue.expression);
      expect(find.text(clue.line.en), findsOneWidget);
      await _wait(tester, 1400);
      expect(_state(tester), TilikAnimationState.thinking);
      expect(find.text('Don\'t rush your decision.'), findsOneWidget);
    });

    testWidgets('rebuilding or collapsing does not start it over, nor does building him anew', (tester) async {
      final c = MascotController();
      final state = await _load();
      await tester.pumpWidget(_app(companion(c), state));
      c.onEvidence(EvidenceKind.sms);
      await _wait(tester, 700);
      expect(_picture(tester), _packOrder[3]);
      for (final collapsed in [false, true, false]) {
        await tester.pumpWidget(_app(companion(c, collapsed: collapsed), state));
        await tester.pump();
        expect(_picture(tester), _packOrder[3], reason: 'collapsed: $collapsed');
      }
      await _wait(tester, 1000);
      expect(_state(tester), TilikAnimationState.idle);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(companion(c), state));
      await _wait(tester, 600);
      expect(_state(tester), TilikAnimationState.idle);
      expect(find.text('Read it carefully.'), findsOneWidget);
      expect(audio.of(Sfx.think), 1);
    });

    testWidgets('stands still and silent while its page is covered', (tester) async {
      final c = MascotController();
      final state = await _load();
      await tester.pumpWidget(_app(companion(c), state));
      c.onEvidence(EvidenceKind.sms);
      await _wait(tester, 100);
      await tester.pumpWidget(_app(companion(c), state, ticking: false));
      await tester.pump();
      final at = _picture(tester);
      await tester.pump(const Duration(seconds: 3));
      expect(_picture(tester), at);
      expect(audio.of(Sfx.think), 0);
      await tester.pumpWidget(_app(companion(c), state));
      await _wait(tester, 400);
      expect(_state(tester), TilikAnimationState.idle, reason: 'the moment has passed');
      expect(audio.of(Sfx.think), 0, reason: 'no late chime');
    });

    testWidgets('with reduced motion: the static picture, the line and its screen-reader text', (tester) async {
      final handle = tester.ensureSemantics();
      final c = MascotController();
      await tester.pumpWidget(_app(companion(c), await _load(lang: 'ms'), reduce: true));
      c.onEvidence(EvidenceKind.email);
      await tester.pump();
      expect([for (final i in tester.widgetList<Image>(find.byType(Image))) _assetOf(i)], [_static]);
      expect(find.bySemanticsLabel('TILIK berkata: Setiap bukti perlu diperiksa.'), findsOneWidget);
      expect(find.bySemanticsLabel(TilikExpression.thinking.description.ms), findsOneWidget);
      await _wait(tester, 2700);
      expect(_state(tester), TilikAnimationState.idle);
      expect(find.bySemanticsLabel('TILIK berkata: Setiap bukti perlu diperiksa.'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('switched off in Settings: no picture, no line, no sound', (tester) async {
      final c = MascotController();
      imageCache.clear();
      imageCache.clearLiveImages();
      await tester.pumpWidget(_app(companion(c), await _load(extra: {'companion': false})));
      c.onEvidence(EvidenceKind.sms);
      await _wait(tester, 3000);
      expect(_figure, findsNothing);
      expect(audio.played, isEmpty);
      expect(imageCache.currentSize + imageCache.pendingImageCount, 0, reason: 'nothing is decoded for him either');
      expect(tester.takeException(), isNull);
    });
  });

  ScamCase caseOpeningWith(EvidenceKind kind) => allCases.firstWhere((c) => c.artifacts.first.kind == kind);

  group('the investigation', () {
    /// Opens the case as the player does, from another page, with its transition.
    Future<AppState> open(
      WidgetTester tester,
      ScamCase scamCase, {
      String lang = 'en',
      Size size = const Size(411, 914),
      double textScale = 1,
      Map<String, Object> extra = const {},
      Widget? page,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      // A real phone has a status bar and a gesture bar, and they cost room.
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final state = await _load(lang: lang, extra: extra);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            key: UniqueKey(),
            navigatorKey: nav,
            theme: buildTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(lang),
            home: const SizedBox(),
          ),
        ),
      );
      nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => page ?? InvestigationScreen(scamCase: scamCase)));
      await tester.pump();
      return state;
    }

    void tapSeg(WidgetTester tester, Seg seg) =>
        tester.widget<InvestigationScope>(find.byType(InvestigationScope)).onSegTap(seg);

    Seg clueIn(ScamCase c, [int artifact = 0]) => c.artifacts[artifact].segs.firstWhere((s) => s.clue != null);

    // No case opens on a website after another kind, so it is found by its first piece of evidence.
    for (final kind in EvidenceKind.values) {
      testWidgets('opening a case on ${kind.name}: he waits for the page, looks once, then invites', (tester) async {
        final c = caseOpeningWith(kind);
        await open(tester, c);
        await _wait(tester, 100);
        expect(_state(tester), TilikAnimationState.idle, reason: 'the page is still coming in');
        await _wait(tester, 400);
        expect(_state(tester), TilikAnimationState.thinking);
        expect(find.text(_lines[kind]!.$2), findsOneWidget);
        await _wait(tester, 1500);
        expect(_state(tester), TilikAnimationState.idle);
        await _wait(tester, 1500);
        expect(find.text(_invite), findsOneWidget);
        expect(audio.of(Sfx.messageArrive), 1);
        expect(audio.of(Sfx.think), 1);
        expect(audio.voices, [TilikVoice.letsInvestigate]);
      });
    }

    testWidgets('in Malay', (tester) async {
      await open(tester, caseOpeningWith(EvidenceKind.chat), lang: 'ms');
      await _wait(tester, 600);
      expect(find.text('Apa yang kamu perasan?'), findsOneWidget);
    });

    testWidgets('a new piece of evidence once, going back to it never', (tester) async {
      final c = allCases.firstWhere((c) => c.artifacts.length > 1);
      await open(tester, c);
      await _wait(tester, 4000);
      expect(audio.of(Sfx.think), 1);
      Future<void> tab(int i) async {
        await tester.tap(find.text(c.artifacts[i].tabLabel.en));
        await _wait(tester, 100);
      }

      await tab(1);
      expect(_state(tester), TilikAnimationState.thinking);
      expect(find.text(_lines[c.artifacts[1].kind]!.$2), findsOneWidget);
      await _wait(tester, 4000);
      expect(audio.of(Sfx.think), 2);
      for (final i in [0, 1, 0]) {
        await tab(i);
        expect(_state(tester), TilikAnimationState.idle, reason: 'evidence $i was seen before');
      }
      await _wait(tester, 2000);
      expect(audio.of(Sfx.think), 2);
      expect(audio.of(Sfx.messageArrive), 2);
    });

    testWidgets('tapping parts of the evidence never makes him think again', (tester) async {
      final c = caseOpeningWith(EvidenceKind.sms);
      await open(tester, c);
      await _wait(tester, 4000);
      for (final seg in c.artifacts.first.segs.toList()) {
        tapSeg(tester, seg);
        await _wait(tester, 40);
        expect(_state(tester), isNot(TilikAnimationState.thinking), reason: seg.text.en);
        tapSeg(tester, seg); // the same part again
        await _wait(tester, 40);
        expect(_state(tester), isNot(TilikAnimationState.thinking), reason: seg.text.en);
      }
      expect(audio.of(Sfx.think), 1);
    });

    testWidgets('a clue found while he is thinking takes over, and he does not invite afterwards', (tester) async {
      final c = caseOpeningWith(EvidenceKind.sms);
      await open(tester, c);
      await _wait(tester, 700);
      expect(_state(tester), TilikAnimationState.thinking);
      tapSeg(tester, clueIn(c));
      await _wait(tester, 300);
      expect(_figure, findsNothing);
      expect(tester.widget<TilikView>(find.byType(TilikView)).expression, TilikExpression.foundClue);
      await _wait(tester, 4000);
      expect(_state(tester), TilikAnimationState.idle);
      expect(find.text(_invite), findsNothing);
      expect(audio.voices, isNot(contains(TilikVoice.letsInvestigate)));
    });

    testWidgets('the decision page and back does not replay it', (tester) async {
      await open(tester, caseOpeningWith(EvidenceKind.email));
      await _wait(tester, 4000);
      await tester.tap(find.text('Make decision'));
      await _wait(tester, 600);
      expect(find.byType(TilikCompanion), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _wait(tester, 600);
      expect(find.byType(TilikCompanion), findsOneWidget);
      expect(_state(tester), TilikAnimationState.idle);
      expect(audio.of(Sfx.think), 1);
    });

    testWidgets('leaving the case mid-thought stops everything', (tester) async {
      await open(tester, caseOpeningWith(EvidenceKind.sms));
      await _wait(tester, 500);
      expect(_state(tester), TilikAnimationState.thinking);
      await tester.pumpWidget(const SizedBox());
      await _wait(tester, 3000);
      expect(tester.binding.transientCallbackCount, 0);
      expect(audio.of(Sfx.think), 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a short phone he starts large and makes room for an explanation', (tester) async {
      final c = caseOpeningWith(EvidenceKind.sms);
      await open(tester, c, size: const Size(360, 640));
      await _wait(tester, 600);
      expect(tester.getSize(_figure.last).height, 72);
      expect(find.text('Read it carefully.'), findsOneWidget);
      tapSeg(tester, clueIn(c));
      await _wait(tester, 4000);
      expect(tester.widget<TilikCompanion>(find.byType(TilikCompanion)).collapsed, isTrue);
      await tester.tap(find.byTooltip('Show TILIK'));
      await _wait(tester, 400);
      tapSeg(tester, c.artifacts.first.segs.last);
      await _wait(tester, 400);
      expect(
        tester.widget<TilikCompanion>(find.byType(TilikCompanion)).collapsed,
        isFalse,
        reason: 'the player\'s own choice stays',
      );
    });

    for (final size in const [Size(320, 568), Size(360, 640), Size(360, 740), Size(411, 914), Size(600, 960)]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('fits ${size.width.toInt()}x${size.height.toInt()} at text size $scale, all cases', (tester) async {
          for (final c in allCases) {
            await open(tester, c, lang: 'ms', size: size, textScale: scale);
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 150));
            }
            expect(tester.takeException(), isNull, reason: c.id);
            final height = tester.getSize(_figure.last).height;
            expect(height, inInclusiveRange(72, 104), reason: c.id);
            if (size.height >= 740) expect(height, greaterThanOrEqualTo(80));

            void check(String when) {
              expect(tester.takeException(), isNull, reason: '${c.id} $when');
              final evidence = tester.getRect(find.byType(ListView).first);
              final tilik = tester.getRect(find.byType(TilikCompanion));
              final button = tester.getRect(find.text('Buat keputusan'));
              expect(evidence.bottom, lessThanOrEqualTo(tilik.top + 0.5), reason: '${c.id} $when');
              expect(tilik.bottom, lessThanOrEqualTo(button.top), reason: '${c.id} $when');
              expect(button.bottom, lessThanOrEqualTo(size.height), reason: '${c.id} $when');
              final shared = size.height - evidence.top;
              expect(evidence.height, greaterThanOrEqualTo(shared * 0.4 - 0.5), reason: '${c.id} $when');
              if (size.height >= 640) expect(evidence.height, greaterThan(140), reason: '${c.id} $when');
            }

            check('while he thinks');
            for (final clue in c.clues) {
              final seg = c.allSegs.firstWhere((s) => s.clue == clue.id);
              tapSeg(tester, seg);
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 600));
              check('after ${clue.id}');
            }
          }
        });
      }
    }

    group('briefing', () {
      final c = allCases.first;

      testWidgets('TILIK puts the objective to the player: thinks once, then rests', (tester) async {
        await open(tester, c, page: BriefingScreen(scamCase: c));
        await _wait(tester, 100);
        expect(_state(tester), TilikAnimationState.idle);
        await _wait(tester, 400);
        expect(_state(tester), TilikAnimationState.thinking);
        expect(find.text(c.objective.en), findsOneWidget);
        await _wait(tester, 1500);
        expect(_state(tester), TilikAnimationState.idle);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
        await _wait(tester, 300);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
        await _wait(tester, 300);
        expect(_state(tester), TilikAnimationState.idle, reason: 'scrolling away and back is not a new event');
        expect(audio.of(Sfx.think), 0, reason: 'the chime belongs to evidence');
      });

      testWidgets('reduced motion shows the static picture, and without TILIK the objective stands alone', (
        tester,
      ) async {
        await tester.pumpWidget(_app(BriefingScreen(scamCase: c), await _load(), reduce: true));
        await tester.pump();
        expect(
          [
            for (final i in tester.widgetList<Image>(find.descendant(of: _figure, matching: find.byType(Image))))
              _assetOf(i),
          ],
          [_static],
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_app(BriefingScreen(scamCase: c), await _load(extra: {'companion': false})));
        await tester.pump(const Duration(seconds: 1));
        expect(_figure, findsNothing);
        expect(find.text(c.objective.en), findsOneWidget);
      });
    });
  });
}
