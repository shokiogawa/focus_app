import 'dart:async';

/// Schedules one motion clip after each quiet interval.
class SceneMotionCycle {
  SceneMotionCycle({this.quietInterval = const Duration(seconds: 50)});
  final Duration quietInterval;
  Timer? _timer;

  void schedule(void Function() onReady) {
    cancel();
    _timer = Timer(quietInterval, onReady);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
