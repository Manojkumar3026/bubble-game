import 'package:flame_audio/flame_audio.dart';

class AudioManager {
  static final AudioManager instance = AudioManager._internal();
  AudioManager._internal();

  bool sfxEnabled = true;
  bool musicEnabled = true;

  Future<void> initialize() async {
    await FlameAudio.audioCache.loadAll([
      'sfx/pop.mp3',
      'sfx/fire.mp3',
      'sfx/win.mp3',
      'sfx/lose.mp3',
    ]);
  }

  void playSfx(String name) {
    if (!sfxEnabled) return;
    FlameAudio.play('sfx/$name');
  }

  void playMusic(String name) {
    if (!musicEnabled) return;
    FlameAudio.bgm.play('music/$name');
  }

  void stopMusic() {
    FlameAudio.bgm.stop();
  }

  void setSfxEnabled(bool enabled) {
    sfxEnabled = enabled;
  }

  void setMusicEnabled(bool enabled) {
    musicEnabled = enabled;
    if (!enabled) {
      FlameAudio.bgm.stop();
    }
  }
}
