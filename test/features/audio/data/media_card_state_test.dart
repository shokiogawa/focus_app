import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/audio/data/media_card_state.dart';
import 'package:just_audio/just_audio.dart';

PlaybackState card(bool playing, ProcessingState state) => mediaCardState(
  PlayerState(playing, state),
  position: const Duration(seconds: 12),
  bufferedPosition: const Duration(seconds: 20),
  speed: 1,
);

void main() {
  test('active session publishes pause, stop, and current position', () {
    final state = card(true, ProcessingState.ready);
    expect(state.playing, isTrue);
    expect(state.controls.map((control) => control.action), [
      MediaAction.pause,
      MediaAction.stop,
    ]);
    expect(state.systemActions, contains(MediaAction.playPause));
    expect(state.updatePosition, const Duration(seconds: 12));
  });

  test('paused session offers play, while idle does not offer controls', () {
    final paused = card(false, ProcessingState.ready);
    expect(paused.playing, isFalse);
    expect(paused.controls.first.action, MediaAction.play);
    final idle = card(true, ProcessingState.idle);
    expect(idle.playing, isFalse);
    expect(idle.controls, isEmpty);
  });
}
