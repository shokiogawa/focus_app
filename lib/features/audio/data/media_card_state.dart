import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Describe the active scene for Android's media card and system controls.
PlaybackState mediaCardState(
  PlayerState state, {
  required Duration position,
  required Duration bufferedPosition,
  required double speed,
}) {
  final processingState = switch (state.processingState) {
    ProcessingState.idle => AudioProcessingState.idle,
    ProcessingState.loading => AudioProcessingState.loading,
    ProcessingState.buffering => AudioProcessingState.buffering,
    ProcessingState.ready => AudioProcessingState.ready,
    ProcessingState.completed => AudioProcessingState.completed,
  };
  final active = processingState != AudioProcessingState.idle;
  final playing = active && state.playing &&
      processingState != AudioProcessingState.completed;
  return PlaybackState(
    controls: active
        ? [playing ? MediaControl.pause : MediaControl.play, MediaControl.stop]
        : const [],
    androidCompactActionIndices: active ? const [0] : const [],
    systemActions: active ? const {MediaAction.playPause} : const {},
    playing: playing,
    processingState: processingState,
    updatePosition: position,
    bufferedPosition: bufferedPosition,
    speed: speed,
  );
}
