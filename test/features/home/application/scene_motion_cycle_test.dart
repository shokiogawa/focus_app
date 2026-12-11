import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/home/application/scene_motion_cycle.dart';

void main() {
  test('a video must match the screen orientation', () {
    expect(canPlaySceneVideo(width: 1920, height: 1080, portrait: true), isFalse);
    expect(canPlaySceneVideo(width: 1920, height: 1080, portrait: false), isTrue);
    expect(canPlaySceneVideo(width: 1080, height: 1920, portrait: true), isTrue);
    expect(canPlaySceneVideo(width: 1080, height: 1920, portrait: false), isFalse);
    expect(canPlaySceneVideo(width: 0, height: 1920, portrait: true), isFalse);
    expect(canPlaySceneVideo(width: 1080, height: 1080, portrait: true), isFalse);
  });

  test('default quiet interval is fifty seconds', () {
    expect(SceneMotionCycle().quietInterval, const Duration(seconds: 50));
  });

  test('cancel prevents pending playback', () async {
    final cycle = SceneMotionCycle(quietInterval: Duration.zero);
    var played = false;
    cycle.schedule(() => played = true);
    cycle.cancel();
    await Future<void>.delayed(Duration.zero);
    expect(played, isFalse);
  });

  test('rescheduling replaces pending playback', () async {
    final cycle = SceneMotionCycle(quietInterval: Duration.zero);
    var count = 0;
    cycle.schedule(() => count += 10);
    cycle.schedule(() => count++);
    await Future<void>.delayed(Duration.zero);
    expect(count, 1);
    cycle.cancel();
  });
}
