import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/audio/game_audio.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/mascot/mascot_reactions.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what GameAudio asks the player to do.
class FakeBackend implements AudioBackend {
  final calls = <String>[];
  bool failInit = false;

  @override
  Future<void> init() async {
    if (failInit) throw StateError('no audio device');
  }

  @override
  void sfx(Sfx sfx, double volume) => calls.add('sfx:${sfx.name}@${volume.toStringAsFixed(2)}');

  @override
  Future<void> voice(TilikVoice line, Lang lang, double volume) async => calls.add('voice:${line.name}:${lang.code}');

  @override
  Future<void> playMusic(MusicScene scene, double volume) async =>
      calls.add('music:${scene.name}@${volume.toStringAsFixed(2)}');

  @override
  void setMusicVolume(double volume) => calls.add('musicVolume@${volume.toStringAsFixed(2)}');

  @override
  Future<void> stopMusic({required bool immediately}) async => calls.add('stop:${immediately ? 'now' : 'fade'}');

  @override
  void sting(double volume) => calls.add('sting');

  void clear() => calls.clear();
}

void main() {
  late FakeBackend backend;
  late DateTime now;
  late GameAudio audio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    backend = FakeBackend();
    now = DateTime(2026, 11, 22, 12);
    audio = GameAudio(backend, clock: () => now);
    await audio.init();
  });

  group('defaults', () {
    test('music is off by default; effects and voice are on', () {
      expect(audio.musicEnabled, isFalse);
      expect(audio.sfxEnabled, isTrue);
      expect(audio.voiceEnabled, isTrue);
      expect(audio.desiredMusic, isNull);
      expect(backend.calls.where((c) => c.startsWith('music')), isEmpty);
    });

    test('player settings default the same way', () async {
      final app = await AppState.load();
      expect(app.music, isFalse);
      expect(app.sound, isTrue);
      expect(app.voice, isTrue);
      expect(app.volume, 1.0);
    });
  });

  group('switches are independent', () {
    test('sound effects obey their switch', () {
      audio.play(Sfx.found);
      expect(backend.calls, ['sfx:found@0.90']);
      backend.clear();
      audio.configure(sfx: false);
      audio.play(Sfx.found);
      audio.speak(TilikVoice.goodFind, Lang.en); // voice is a different switch
      expect(backend.calls, ['voice:goodFind:en']);
    });

    test('voice obeys its switch and passes the language', () {
      audio.speak(TilikVoice.caseClosed, Lang.ms);
      expect(backend.calls, ['voice:caseClosed:ms']);
      backend.clear();
      audio.configure(voice: false);
      audio.speak(TilikVoice.caseClosed, Lang.ms);
      audio.play(Sfx.tap); // effects still work
      expect(backend.calls, ['sfx:tap@0.45']);
    });

    test('music obeys its switch and starts the home loop', () {
      audio.configure(music: true);
      expect(backend.calls, ['music:home@0.32']);
      backend.clear();
      audio.configure(music: false);
      expect(backend.calls, ['stop:fade']);
    });

    test('the result sting only plays when music is on', () {
      audio.sting();
      expect(backend.calls, isEmpty);
      audio.configure(music: true);
      backend.clear();
      audio.sting();
      expect(backend.calls, ['sting']);
    });

    test('audio does not depend on reduced motion: nothing here reads it', () {
      // GameAudio has no motion setting at all; switching animation off cannot
      // switch sound off. (The settings are separate fields in AppState.)
      audio.configure(sfx: true);
      audio.play(Sfx.confirm);
      expect(backend.calls, ['sfx:confirm@0.70']);
    });
  });

  group('volume', () {
    test('scales effects and voice, and zero is silent', () {
      audio.configure(volume: 0.5);
      audio.play(Sfx.found);
      expect(backend.calls, ['sfx:found@0.45']);
      backend.clear();
      audio.configure(volume: 0);
      audio.play(Sfx.found);
      audio.speak(TilikVoice.goodFind, Lang.en);
      expect(backend.calls, isEmpty);
    });

    test('changing the volume adjusts the music without restarting it', () {
      audio.configure(music: true);
      backend.clear();
      audio.configure(volume: 0.5);
      expect(backend.calls, ['musicVolume@0.16']);
    });

    test('out-of-range volumes are clamped', () {
      audio.configure(volume: 4);
      expect(audio.volume, 1.0);
      audio.configure(volume: -1);
      expect(audio.volume, 0.0);
    });
  });

  group('no duplicate playback', () {
    test('the same effect twice within a few milliseconds plays once', () {
      audio.play(Sfx.tap);
      audio.play(Sfx.tap);
      expect(backend.calls.length, 1);
      now = now.add(const Duration(milliseconds: 60));
      audio.play(Sfx.tap);
      expect(backend.calls.length, 2);
    });

    test('different effects are not blocked by each other', () {
      audio.play(Sfx.tap);
      audio.play(Sfx.found);
      expect(backend.calls.length, 2);
    });

    test('repeating the same settings does not restart the music', () {
      audio.configure(music: true);
      backend.clear();
      audio.configure(music: true);
      audio.configure(music: true, sfx: true);
      audio.setForeground(true);
      expect(backend.calls, isEmpty);
    });
  });

  group('lifecycle', () {
    test('music stops at once in the background and returns on resume', () {
      audio.configure(music: true);
      backend.clear();
      audio.setForeground(false);
      expect(backend.calls, ['stop:now']);
      expect(audio.desiredMusic, isNull);
      audio.setForeground(true);
      expect(backend.calls, ['stop:now', 'music:home@0.32']);
    });

    test('the sting does not play in the background', () {
      audio.configure(music: true);
      audio.setForeground(false);
      backend.clear();
      audio.sting();
      expect(backend.calls, isEmpty);
    });
  });

  group('music scenes', () {
    test('investigation music while reading evidence, then home again', () {
      audio.configure(music: true);
      final investigation = Object();
      audio.enterScene(investigation, MusicScene.investigation);
      expect(audio.scene, MusicScene.investigation);
      audio.leaveScene(investigation);
      expect(audio.scene, MusicScene.home);
      expect(backend.calls, ['music:home@0.32', 'music:investigation@0.32', 'music:home@0.32']);
    });

    test('investigation to result: the new screen starts before the old one is disposed', () {
      audio.configure(music: true);
      backend.clear();
      final investigation = Object();
      final result = Object();
      audio.enterScene(investigation, MusicScene.investigation);
      // pushReplacement: the result screen is built first...
      audio.enterScene(result, MusicScene.quiet);
      // ...and the investigation screen is disposed afterwards.
      audio.leaveScene(investigation);
      expect(audio.scene, MusicScene.quiet, reason: 'the result screen must win');
      expect(audio.desiredMusic, isNull);
      audio.leaveScene(result);
      expect(audio.scene, MusicScene.home);
      expect(backend.calls.last, 'music:home@0.32');
    });

    test('the quiet scene plays no loop at all', () {
      audio.configure(music: true);
      audio.enterScene(Object(), MusicScene.quiet);
      expect(backend.calls, ['music:home@0.32', 'stop:fade']);
    });
  });

  group('failure', () {
    test('a missing audio device never throws and keeps everything silent', () async {
      final broken = FakeBackend()..failInit = true;
      final a = GameAudio(broken);
      await a.init();
      expect(a.ready, isFalse);
      a.play(Sfx.found);
      a.speak(TilikVoice.goodFind, Lang.en);
      a.configure(music: true);
      a.enterScene(Object(), MusicScene.investigation);
      a.sting();
      expect(broken.calls, isEmpty);
    });

    test('before init, calls are quiet no-ops', () {
      final fresh = GameAudio(FakeBackend());
      fresh.play(Sfx.tap);
      fresh.configure(music: true);
      expect(fresh.desiredMusic, isNull);
    });
  });

  group('settings persistence', () {
    test('voice and volume are saved and restored', () async {
      final app = await AppState.load();
      app.setVoice(false);
      app.setVolume(0.4);
      await Future<void>.delayed(Duration.zero);
      final again = await AppState.load();
      expect(again.voice, isFalse);
      expect(again.volume, closeTo(0.4, 1e-9));
    });

    test('a corrupt volume value falls back safely', () async {
      SharedPreferences.setMockInitialValues({'volume': 7.5});
      final app = await AppState.load();
      expect(app.volume, 1.0);
    });

    test('resetting progress keeps the audio settings', () async {
      final app = await AppState.load();
      app.setVoice(false);
      app.setVolume(0.3);
      app.setMusic(true);
      app.resetProgress();
      expect(app.voice, isFalse);
      expect(app.volume, closeTo(0.3, 1e-9));
      expect(app.music, isTrue);
    });
  });

  group('assets', () {
    test('every sound effect file exists', () {
      for (final s in Sfx.values) {
        expect(File('assets/${s.asset}').existsSync(), isTrue, reason: s.asset);
      }
    });

    test('every music track file exists', () {
      for (final m in MusicScene.values.where((m) => m.asset != null)) {
        expect(File('assets/${m.asset}').existsSync(), isTrue, reason: m.asset);
      }
      expect(File('assets/sounds/music_result.wav').existsSync(), isTrue);
    });

    test('every TILIK voice line has its whistle and a caption', () {
      for (final v in TilikVoice.values) {
        expect(File('assets/voice/chirp/${v.name}.wav').existsSync(), isTrue, reason: v.name);
        expect(v.caption.ms, isNotEmpty);
        expect(v.caption.en, isNotEmpty);
      }
    });

    test('the optional spoken-line folders exist so the build keeps working', () {
      expect(Directory('assets/voice/ms').existsSync(), isTrue);
      expect(Directory('assets/voice/en').existsSync(), isTrue);
    });
  });
}
