import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/focus_records/application/focus_records_controller.dart';
import 'package:focus_app/features/summer_map/application/scene_controller.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('completion requires 60 minutes on the same scene', () async {
    final c = await testContainer();
    final records = c.read(focusRecordsProvider.notifier);
    records.add(1800, scene: 0);
    records.add(1800, scene: 5);
    expect(c.read(completedScenesProvider), isEmpty);
    records.add(1799, scene: 0);
    expect(c.read(completedScenesProvider), isEmpty);
    records.add(1, scene: 0);
    expect(c.read(completedScenesProvider), {0});
    records.add(1800, scene: 5);
    expect(c.read(completedScenesProvider), {0, 5});
  });
  test('initial scene and unlocked scenes', () async {
    final c = await testContainer();
    expect(c.read(sceneProvider), (selected: 5, playing: true, immersive: false));
    expect(c.read(unlockedScenesProvider), {0, 1, 2, 3, 4, 5, 6, 7, 8});
  });
  test('all scenes are selectable without purchases or focus records', () async {
    final c = await testContainer();
    final controller = c.read(sceneProvider.notifier);
    for (var i = 0; i < 9; i++) {
      controller.choose(i);
      expect(c.read(sceneProvider).selected, i);
    }
    controller.step(1);
    expect(c.read(sceneProvider).selected, 0);
    controller.step(-1);
    expect(c.read(sceneProvider).selected, 8);
  });
  test('playback and immersive controls update independently', () async {
    final c = await testContainer();
    final controller = c.read(sceneProvider.notifier);
    controller.togglePlay();
    controller.toggleImmersive();
    expect(c.read(sceneProvider), (selected: 5, playing: false, immersive: true));
    controller.choose(0);
    expect(c.read(sceneProvider), (selected: 0, playing: true, immersive: true));
    controller.setPlaying(false);
    expect(c.read(sceneProvider).playing, isFalse);
  });
}
