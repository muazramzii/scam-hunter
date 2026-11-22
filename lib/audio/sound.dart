import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Every sound effect the app plays. Files live in assets/sounds and are
/// synthesized by tool/generate_sounds.py (no third-party audio).
enum Sfx {
  tap(0.45),
  found(0.9),
  miss(0.5), // kept quieter than discovery so a wrong tap never feels like a penalty
  hint(0.7),
  confirm(0.7),
  success(0.9),
  gentle(0.65),
  coin(0.8);

  const Sfx(this.volume);
  final double volume;
}

/// Plays sound effects and the optional ambient music.
///
/// - Effects use low-latency pools, mix with the player's own audio (they never
///   pause Spotify or a podcast) and respect the phone's silent mode.
/// - Music loops quietly, also mixing with other audio, and only plays while
///   the app is in the foreground and the player has switched it on.
/// - Until [init] succeeds (e.g. in widget tests) every call is a no-op.
class Sound {
  Sound._();
  static final Sound instance = Sound._();

  static const _musicVolume = 0.32;

  final Map<Sfx, AudioPool> _pools = {};
  AudioPlayer? _music;
  bool _ready = false;
  bool _musicWanted = false;
  bool _foreground = true;
  Timer? _fade;

  Future<void> init() async {
    try {
      // Effects play on the media stream as game sounds, like most Android
      // games: the volume keys control them, and they never take audio focus
      // from the player's own music. The in-app "Sound effects" switch mutes them.
      final effects = AudioContext(
        android: const AudioContextAndroid(
          usageType: AndroidUsageType.game,
          contentType: AndroidContentType.sonification,
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.ambient,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
      );
      for (final s in Sfx.values) {
        _pools[s] = await AudioPool.create(
          source: AssetSource('sounds/${s.name}.wav'),
          maxPlayers: s == Sfx.tap || s == Sfx.found ? 3 : 2,
          audioContext: effects,
        );
      }
      final music = AudioPlayer(playerId: 'ambient');
      await music.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setSource(AssetSource('sounds/ambient_loop.wav'));
      await music.setVolume(0);
      _music = music;
      _ready = true;
      _applyMusic();
    } catch (e) {
      debugPrint('Sound unavailable: $e');
    }
  }

  void play(Sfx s) {
    if (!_ready) return;
    _pools[s]?.start(volume: s.volume).catchError((Object e) {
      debugPrint('Could not play ${s.name}: $e');
      return () async {};
    });
  }

  /// The player's setting.
  void setMusic(bool on) {
    _musicWanted = on;
    _applyMusic();
  }

  /// Follows the app lifecycle so music never plays in the background.
  void setForeground(bool foreground) {
    _foreground = foreground;
    _applyMusic();
  }

  /// Brings the music player to the state the setting and lifecycle ask for,
  /// judged from the player's real state, so overlapping calls can't drift.
  void _applyMusic() {
    final music = _music;
    if (!_ready || music == null) return;
    final shouldPlay = _musicWanted && _foreground;
    final playing = music.state == PlayerState.playing;
    _fade?.cancel();
    if (shouldPlay) {
      if (!playing) {
        music.setVolume(0);
        music.resume();
      }
      _rampVolume(music, to: _musicVolume, ms: playing ? 400 : 1500);
    } else if (!_foreground) {
      // Leaving the app: stop straight away.
      music.pause();
      music.setVolume(0);
    } else if (playing) {
      _rampVolume(music, to: 0, ms: 500, then: () {
        // Only pause if nobody switched it back on during the fade.
        if (!(_musicWanted && _foreground)) music.pause();
      });
    }
  }

  /// Fades from the player's current volume to [to].
  void _rampVolume(AudioPlayer p, {required double to, required int ms, VoidCallback? then}) {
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
}
