import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/home/application/scene_motion_cycle.dart';

void main() {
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
