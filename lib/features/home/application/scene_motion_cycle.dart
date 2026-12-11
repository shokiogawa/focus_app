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

/// Avoid cropping a landscape clip into a portrait background or vice versa.
bool canPlaySceneVideo({
  required double width,
  required double height,
  required bool portrait,
}) {
  if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
    return false;
  }
  return portrait ? height > width : width > height;
}
