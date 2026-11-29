import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

class BgmPlayer {
  final AudioPlayer _player = AudioPlayer();

  Stream<PlayerState> get playerStates => _player.playerStateStream;
  Stream<PlayerException> get errors => _player.errorStream;
  Future<void> load(String asset, String title) async {
    await _player.stop();
    await _player.setAudioSource(AudioSource.asset(asset, tag: MediaItem(id: asset, title: title, album: 'あの夏のつづき')));
    await _player.setLoopMode(LoopMode.one);
  }
  Future<void> volume(double value) => _player.setVolume(value.clamp(0.0, 1.0).toDouble());
  Future<void> pause() => _player.pause();
  Future<void> stop() => _player.stop();
  Future<void> play() => _player.play();
  Future<void> dispose() => _player.dispose();
}
