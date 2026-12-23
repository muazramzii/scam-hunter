import 'package:flutter/foundation.dart';

import 'audio_backend.dart';
import 'game_audio.dart';

export 'game_audio.dart';

/// The app's audio. Rules live in [GameAudio]; the real player is behind it.
class Sound {
  Sound._();
  static GameAudio _instance = GameAudio(AudioplayersBackend());
  static GameAudio get instance => _instance;

  /// Lets tests listen to what a screen would play.
  @visibleForTesting
  static set instance(GameAudio audio) => _instance = audio;
}
