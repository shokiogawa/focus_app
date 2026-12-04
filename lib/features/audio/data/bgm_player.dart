import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class BgmPlayer extends BaseAudioHandler {
  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _ambient = AudioPlayer(handleAudioSessionActivation: false, handleInterruptions: false);
  bool _hasBgm = false, _hasAmbient = false;
  bool _loading = false;
  late final StreamSubscription<PlayerState> _subscription;

  BgmPlayer() {
    _subscription = _player.playerStateStream.listen((event) {
      if (_loading) return;
      playbackState.add(PlaybackState(
        controls: [event.playing ? MediaControl.pause : MediaControl.play, MediaControl.stop],
        androidCompactActionIndices: const [0],
        playing: event.playing,
        processingState: switch (event.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
      ));
      if (!event.playing && _ambient.playing) unawaited(_ambient.pause());
    });
  }

  Stream<PlayerState> get playerStates => _player.playerStateStream;
  Stream<PlayerException> get errors => _player.errorStream;
  Future<void> load(String? bgm, String title, {String? ambient}) async {
    _loading = true;
    try {
      await stop();
      _hasBgm = bgm != null;
      _hasAmbient = bgm != null && ambient != null;
      await _player.setAudioSource(AudioSource.asset(bgm ?? ambient!));
      await _player.setLoopMode(LoopMode.one);
      if (_hasAmbient) {
        await _ambient.setAudioSource(AudioSource.asset(ambient!));
        await _ambient.setLoopMode(LoopMode.one);
      }
      mediaItem.add(MediaItem(id: bgm ?? ambient!, title: title, album: 'あの夏のつづき'));
    } finally {
      _loading = false;
    }
  }
  Future<void> volume(double bgm, double ambient) async {
    await _player.setVolume((_hasBgm ? bgm : ambient).clamp(0.0, 1.0).toDouble());
    await _ambient.setVolume(ambient.clamp(0.0, 1.0).toDouble());
  }
  @override
  Future<void> pause() async {
    await _ambient.pause();
    await _player.pause();
  }
  @override
  Future<void> stop() async {
    await _ambient.stop();
    await _player.stop();
  }
  @override
  Future<void> play() async {
    if (_hasAmbient && !_ambient.playing) unawaited(_ambient.play().catchError((Object e) {}));
    if (!_player.playing) unawaited(_player.play().catchError((Object e) {}));
  }
  Future<void> dispose() async {
    await _subscription.cancel();
    await _ambient.dispose();
    await _player.dispose();
  }
}
