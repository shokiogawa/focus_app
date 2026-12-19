import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/audio/data/playback_intent.dart';

void main() {
  test('temporary interruption preserves playback intent', () {
    final state = PlaybackIntent()..request(true);
    expect(state.shouldPlay, isTrue);
    state.interrupt();
    expect(state.shouldPlay, isFalse);
    state.endInterruption();
    expect(state.shouldPlay, isTrue);
  });

  test('ambient follows the primary after the interruption, not before', () {
    final state = PlaybackIntent()..request(true);
    bool playsAmbient(bool primary) => state.shouldPlayAmbient(
      available: true,
      primaryReadyAndPlaying: primary,
    );
    expect(playsAmbient(true), isTrue);
    state.interrupt();
    expect(playsAmbient(true), isFalse);
    state.endInterruption();
    expect(playsAmbient(false), isFalse);
    expect(playsAmbient(true), isTrue);
  });

  test('primary rebuffering keeps ambience playing without starting it', () {
    final state = PlaybackIntent()..request(true);
    bool playsAmbient({
      required bool alreadyPlaying,
      bool available = true,
      bool bufferingAndPlaying = true,
    }) => state.shouldPlayAmbient(
      available: available,
      primaryReadyAndPlaying: false,
      primaryBufferingAndPlaying: bufferingAndPlaying,
      ambientAlreadyPlaying: alreadyPlaying,
    );

    expect(playsAmbient(alreadyPlaying: true), isTrue);
    expect(playsAmbient(alreadyPlaying: false), isFalse);
    expect(playsAmbient(alreadyPlaying: true, available: false), isFalse);
    expect(playsAmbient(alreadyPlaying: true, bufferingAndPlaying: false),
        isFalse);
    state.interrupt();
    expect(playsAmbient(alreadyPlaying: true), isFalse);
    state.endInterruption();
    state.request(false);
    expect(playsAmbient(alreadyPlaying: true), isFalse);

    state.request(true);
    state.cancelInterruption();
    expect(playsAmbient(alreadyPlaying: true), isFalse);
  });

  test('manual pause during an interruption prevents auto-resume', () {
    final state = PlaybackIntent()..request(true)..interrupt();
    state.request(false);
    state.endInterruption();
    expect(state.shouldPlay, isFalse);
  });

  test('a permanent loss or route change requires an explicit play', () {
    final state = PlaybackIntent()..request(true)..interrupt();
    state.cancelInterruption();
    state.endInterruption();
    expect(state.shouldPlay, isFalse);
    state.request(true);
    expect(state.shouldPlay, isTrue);
  });

  test('does not resume until overlapping interruptions have ended', () {
    final state = PlaybackIntent()..request(true)..interrupt()..interrupt();
    state.endInterruption();
    expect(state.shouldPlay, isFalse);
    state.endInterruption();
    expect(state.shouldPlay, isTrue);
  });
}
