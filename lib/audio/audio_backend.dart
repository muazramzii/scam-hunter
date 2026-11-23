import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/lang.dart';
import '../mascot/mascot_reactions.dart';
import 'game_audio.dart';

/// Plays the bundled audio with the `audioplayers` package. Everything is
/// local: no streaming and no network.
///
/// - Effects use low-latency pools on the game stream, so they mix with the
///   player's own audio and never take audio focus.
/// - Music and voice also mix with other audio and follow the media volume.
/// - A file that is missing or fails to load is skipped; the rest keeps working.
class AudioplayersBackend implements AudioBackend {
  final Map<Sfx, AudioPool> _pools = {};
  AudioPlayer? _music;
  AudioPlayer? _voice;
  AudioPlayer? _sting;
  MusicScene? _current;
  Timer? _fade;
  int _token = 0;
  Set<String> _spokenAssets = {};

  @override
  Future<void> init() async {
    final effects = AudioContext(
      android: const AudioContextAndroid(
        usageType: AndroidUsageType.game,
        contentType: AndroidContentType.sonification,
        audioFocus: AndroidAudioFocus.none,
      ),
      // The ambient category already mixes with other audio, and audioplayers
      // rejects mixWithOthers for it (that assertion switched all sound off).
      iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient, options: const {}),
    );
    // Loaded together: one after another took about six seconds on a slow device.
    await Future.wait([
      for (final s in Sfx.values)
        () async {
          try {
            _pools[s] = await AudioPool.create(
              source: AssetSource(s.asset),
              maxPlayers: s == Sfx.tap || s == Sfx.found ? 3 : 2,
              audioContext: effects,
            );
          } catch (e) {
            debugPrint('Skipping sound ${s.name}: $e');
          }
        }(),
    ]);
    final mix = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
    _music = AudioPlayer(playerId: 'music');
    await _music!.setAudioContext(mix);
    await _music!.setReleaseMode(ReleaseMode.loop);
    _voice = AudioPlayer(playerId: 'voice');
    await _voice!.setAudioContext(mix);
    _sting = AudioPlayer(playerId: 'sting');
    await _sting!.setAudioContext(mix);
    await _sting!.setReleaseMode(ReleaseMode.stop);
    await _listSpokenLines();
  }

  /// Real spoken lines are optional: any file added under assets/voice/ms or
  /// assets/voice/en is used automatically, with the whistle as the fallback.
  Future<void> _listSpokenLines() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _spokenAssets =
          manifest
              .listAssets()
              .where((a) => a.startsWith('assets/voice/ms/') || a.startsWith('assets/voice/en/'))
              .where((a) => a.endsWith('.wav') || a.endsWith('.mp3') || a.endsWith('.ogg'))
              .toSet();
    } catch (e) {
      debugPrint('Could not list voice assets: $e');
    }
  }

  @override
  void sfx(Sfx sfx, double volume) {
    _pools[sfx]?.start(volume: volume).catchError((Object e) {
      debugPrint('Could not play ${sfx.name}: $e');
      return () async {};
    });
  }

  @override
  Future<void> voice(TilikVoice line, Lang lang, double volume) async {
    final p = _voice;
    if (p == null) return;
    try {
      String? spoken;
      for (final ext in const ['wav', 'mp3', 'ogg']) {
        final candidate = 'assets/voice/${lang.code}/${line.name}.$ext';
        if (_spokenAssets.contains(candidate)) spoken = 'voice/${lang.code}/${line.name}.$ext';
      }
      await p.stop();
      await p.setVolume(volume);
      await p.play(AssetSource(spoken ?? 'voice/chirp/${line.name}.wav'));
    } catch (e) {
      debugPrint('Could not play voice ${line.name}: $e');
    }
  }

  @override
  Future<void> playMusic(MusicScene scene, double volume) async {
    final p = _music;
    final asset = scene.asset;
    if (p == null || asset == null) return;
    final token = ++_token;
    _fade?.cancel();
    try {
      if (scene != _current) {
        if (p.state == PlayerState.playing) {
          await _rampAsync(p, to: 0, ms: 250);
          if (token != _token) return;
        }
        await p.setSource(AssetSource(asset));
        if (token != _token) return;
        _current = scene;
        await p.setVolume(0);
        await p.resume();
        _ramp(p, to: volume, ms: 1500);
      } else {
        final playing = p.state == PlayerState.playing;
        if (!playing) {
          await p.setVolume(0);
          await p.resume();
        }
        _ramp(p, to: volume, ms: playing ? 400 : 1500);
      }
    } catch (e) {
      debugPrint('Could not play music: $e');
    }
  }

  @override
  void setMusicVolume(double volume) {
    final p = _music;
    if (p == null) return;
    _fade?.cancel();
    _ramp(p, to: volume, ms: 150);
  }

  @override
  Future<void> stopMusic({required bool immediately}) async {
    final p = _music;
    if (p == null) return;
    final token = ++_token;
    _fade?.cancel();
    try {
      if (immediately) {
        // Leaving the app: stop straight away, no fade.
        await p.pause();
        await p.setVolume(0);
      } else if (p.state == PlayerState.playing) {
        _ramp(
          p,
          to: 0,
          ms: 500,
          then: () {
            // Only pause if nobody started something new during the fade.
            if (token == _token) p.pause();
          },
        );
      }
    } catch (e) {
      debugPrint('Could not stop music: $e');
    }
  }

  @override
  void sting(double volume) {
    final p = _sting;
    if (p == null) return;
    p.stop().then((_) => p.setVolume(volume)).then((_) => p.play(AssetSource('sounds/music_result.wav'))).catchError((
      Object e,
    ) {
      debugPrint('Could not play sting: $e');
    });
  }

  void _ramp(AudioPlayer p, {required double to, required int ms, VoidCallback? then}) {
    const stepMs = 50;
    final steps = (ms ~/ stepMs).clamp(1, 1000);
    final from = p.volume;
    var i = 0;
    _fade = Timer.periodic(const Duration(milliseconds: stepMs), (t) {
      i++;
      p.setVolume(from + (to - from) * (i / steps));
      if (i >= steps) {
        t.cancel();
        then?.call();
      }
    });
  }

  Future<void> _rampAsync(AudioPlayer p, {required double to, required int ms}) {
    final done = Completer<void>();
    _ramp(p, to: to, ms: ms, then: done.complete);
    return done.future;
  }
}
