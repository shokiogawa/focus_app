import 'dart:collection';

/// An in-memory diagnostic log. It never sends or saves anything on its own.
class AudioDiagnostics {
  AudioDiagnostics({this.capacity = 80, int Function()? elapsedMilliseconds})
      : assert(capacity > 0),
        _elapsed = elapsedMilliseconds ?? _defaultClock() {
    record('start');
  }

  static const enabled = bool.fromEnvironment('NATUMORI_AUDIO_DIAGNOSTICS');
  static final shared = AudioDiagnostics();
  final int capacity;
  final int Function() _elapsed;
  final _events = Queue<String>();

  static int Function() _defaultClock() {
    final watch = Stopwatch()..start();
    return () => watch.elapsedMilliseconds;
  }

  void record(String event) {
    if (_events.length == capacity) _events.removeFirst();
    _events.addLast('${_elapsed()}ms $event');
  }

  String get snapshot => 'natumori audio diagnostics (elapsed)\n'
      '${_events.join('\n')}';
}
