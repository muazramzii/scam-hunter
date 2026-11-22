import 'audio_backend.dart';
import 'game_audio.dart';

export 'game_audio.dart';

/// The app's audio. Rules live in [GameAudio]; the real player is behind it.
class Sound {
  Sound._();
  static final GameAudio instance = GameAudio(AudioplayersBackend());
}
