import 'package:flutter/foundation.dart';

import '../l10n/lang.dart';
import '../mascot/mascot_reactions.dart';

/// Every sound effect the app plays. Files live in assets/sounds and are
/// synthesized by tool/generate_sounds.py (no third-party audio).
///
/// The blueprint's ids map as: sfx_tap=tap, sfx_message_arrive=messageArrive,
/// sfx_found_clue=found, sfx_good_sign=goodSign, sfx_miss=miss, sfx_hint=hint,
/// sfx_confirm=confirm, sfx_stamp_scam=stampScam, sfx_stamp_legit=stampLegit,
/// sfx_reward=coin, sfx_level_up=levelUp, sfx_achievement=achievement,
/// sfx_chapter_unlock=chapterUnlock, sfx_confetti=confetti. V1's `success`
/// (celebrate) and `gentle` keep their names. [think] goes with TILIK raising
/// his magnifier over new evidence.
enum Sfx {
  tap(0.45),
  found(0.9),
  miss(0.5), // quieter than discovery so a wrong tap never feels like a penalty
  hint(0.7),
  confirm(0.7),
  success(0.9),
  gentle(0.65),
  coin(0.8),
  messageArrive(0.6, 'message_arrive'),
  goodSign(0.8, 'good_sign'),
  stampScam(0.9, 'stamp_scam'),
  stampLegit(0.8, 'stamp_legit'),
  levelUp(0.9, 'level_up'),
  achievement(0.9),
  chapterUnlock(0.8, 'chapter_unlock'),
  confetti(0.5),
  think(0.5); // under the reading, never over it

  const Sfx(this.volume, [this.file]);
  final double volume;
  final String? file;

  /// Asset path relative to the assets folder.
  String get asset => 'sounds/${file ?? name}.wav';
}

/// What the background music is doing for the screen the player is on.
enum MusicScene {
  /// Light, curious loop for home, cases and profile.
  home('sounds/ambient_loop.wav'),

  /// A slower, sparser loop while reading evidence.
  investigation('sounds/music_investigation.wav'),

  /// No loop at all (the result screen plays a one-off sting instead).
  quiet(null);

  const MusicScene(this.asset);
  final String? asset;
}

/// The thing that actually makes sound. Kept small so the rules in
/// [GameAudio] can be tested without a device.
abstract interface class AudioBackend {
  Future<void> init();
  void sfx(Sfx sfx, double volume);
  Future<void> voice(TilikVoice line, Lang lang, double volume);
  Future<void> playMusic(MusicScene scene, double volume);
  void setMusicVolume(double volume);
  Future<void> stopMusic({required bool immediately});
  void sting(double volume);
}

/// All audio decisions in one place: which sounds are allowed, how loud they
/// are, which music fits the screen, and what happens in the background.
///
/// Sound effects, character voice and music have separate switches, and none of
/// them depends on the reduced-motion setting. Until [init] succeeds (and in
/// widget tests) every call is a quiet no-op, so audio can never break play.
class GameAudio {
  GameAudio(this._backend, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final AudioBackend _backend;
  final DateTime Function() _now;

  static const musicVolume = 0.32;
  static const _dedupe = Duration(milliseconds: 45);

  bool _ready = false;
  bool _sfx = true;
  bool _voice = true;
  bool _music = false;
  double _volume = 1.0;
  bool _foreground = true;
  final List<(Object, MusicScene)> _scenes = [];

  MusicScene? _playing;
  double _playingVolume = -1;
  final Map<Sfx, DateTime> _lastPlayed = {};

  bool get ready => _ready;
  bool get sfxEnabled => _sfx;
  bool get voiceEnabled => _voice;
  bool get musicEnabled => _music;
  double get volume => _volume;

  /// The scene of the screen that entered most recently; home by default.
  MusicScene get scene => _scenes.isEmpty ? MusicScene.home : _scenes.last.$2;

  /// The music that should be audible right now, or null for silence.
  MusicScene? get desiredMusic => _ready && _music && _foreground && _volume > 0 && scene.asset != null ? scene : null;

  Future<void> init() async {
    try {
      await _backend.init();
      _ready = true;
      _applyMusic();
    } catch (e) {
      debugPrint('Audio unavailable: $e');
    }
  }

  /// Applies the player's settings. Only what is given changes.
  void configure({bool? sfx, bool? voice, bool? music, double? volume}) {
    _sfx = sfx ?? _sfx;
    _voice = voice ?? _voice;
    _music = music ?? _music;
    _volume = (volume ?? _volume).clamp(0.0, 1.0);
    _applyMusic();
  }

  void play(Sfx s) {
    if (!_ready || !_sfx || _volume <= 0) return;
    // A rebuild or a double tap must not stack the same sound on itself.
    final now = _now();
    final last = _lastPlayed[s];
    if (last != null && now.difference(last) < _dedupe) return;
    _lastPlayed[s] = now;
    _backend.sfx(s, (s.volume * _volume).clamp(0.0, 1.0));
  }

  /// TILIK's voice. Always accompanied by a caption in the UI, so it is only
  /// ever an extra.
  void speak(TilikVoice line, Lang lang) {
    if (!_ready || !_voice || _volume <= 0) return;
    _backend.voice(line, lang, (0.8 * _volume).clamp(0.0, 1.0));
  }

  /// The one-off music sting on the result screen. Only if music is on.
  void sting() {
    if (!_ready || !_music || !_foreground || _volume <= 0) return;
    _backend.sting((0.55 * _volume).clamp(0.0, 1.0));
  }

  /// A screen says which music fits it. Screens are tracked by owner, because
  /// when one route replaces another the new screen can start before the old
  /// one is disposed; the most recent one that is still open wins.
  void enterScene(Object owner, MusicScene scene) {
    _scenes.removeWhere((e) => identical(e.$1, owner));
    _scenes.add((owner, scene));
    _applyMusic();
  }

  void leaveScene(Object owner) {
    _scenes.removeWhere((e) => identical(e.$1, owner));
    _applyMusic();
  }

  /// Follows the app lifecycle: music stops the moment the app leaves the screen.
  void setForeground(bool foreground) {
    _foreground = foreground;
    _applyMusic();
  }

  /// Brings the music to the state the settings, screen and lifecycle ask for,
  /// calling the backend only when something actually changed.
  void _applyMusic() {
    final target = desiredMusic;
    final volume = musicVolume * _volume;
    if (target == null) {
      if (_playing != null) {
        _playing = null;
        _playingVolume = -1;
        _backend.stopMusic(immediately: !_foreground);
      }
      return;
    }
    if (target != _playing) {
      _playing = target;
      _playingVolume = volume;
      _backend.playMusic(target, volume);
    } else if ((volume - _playingVolume).abs() > 0.001) {
      _playingVolume = volume;
      _backend.setMusicVolume(volume);
    }
  }
}
