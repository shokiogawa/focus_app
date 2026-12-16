/// The OS can pause playback without changing what the user requested.
class PlaybackIntent {
  bool _requested = false;
  int _interruptions = 0;

  bool get shouldPlay => _requested && _interruptions == 0;

  bool shouldPlayAmbient({
    required bool available,
    required bool primaryReadyAndPlaying,
  }) => shouldPlay && available && primaryReadyAndPlaying;

  void request(bool playing) => _requested = playing;

  void interrupt() => _interruptions++;

  void endInterruption() {
    if (_interruptions > 0) _interruptions--;
  }

  void cancelInterruption() {
    _requested = false;
    _interruptions = 0;
  }
}
