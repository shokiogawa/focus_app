import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../focus_records/application/focus_records_controller.dart';
import '../../purchase/application/purchase_controller.dart';
import '../domain/scene.dart';

const sceneGoalSeconds = 3600;
final completedScenesProvider = Provider<Set<int>>((ref) {
  final seconds = ref.watch(focusRecordsProvider.select((s) => s.sceneSeconds));
  return Set.unmodifiable(List.generate(scenes.length, (i) => i)
      .where((i) => (seconds[i] ?? 0) >= sceneGoalSeconds));
});

typedef SceneState = ({int selected, bool playing, bool immersive});
final unlockedScenesProvider = Provider<Set<int>>((ref) {
  final seconds = ref.watch(focusRecordsProvider.select((s) => s.totalSeconds));
  final owned = ref.watch(purchaseProvider.select((s) => s.owned));
  return Set<int>.unmodifiable(List.generate(scenes.length, (i) => i).where((i) => scenes[i].paid ? owned.contains(i) : seconds >= scenes[i].hours * 3600));
});
final sceneProvider = NotifierProvider<SceneController, SceneState>(SceneController.new);

class SceneController extends Notifier<SceneState> {
  @override
  SceneState build() => (selected: 5, playing: true, immersive: false);
  void choose(int i) {
    if (!ref.read(unlockedScenesProvider).contains(i)) return;
    state = (selected: i, playing: true, immersive: state.immersive);
  }
  void step(int direction) {
    final list = ref.read(unlockedScenesProvider).toList();
    choose(list[(list.indexOf(state.selected) + direction + list.length) % list.length]);
  }
  void setPlaying(bool playing) {
    if (state.playing == playing) return;
    state = (selected: state.selected, playing: playing, immersive: state.immersive);
  }
  void togglePlay() => setPlaying(!state.playing);
  void toggleImmersive() => state = (selected: state.selected, playing: state.playing, immersive: !state.immersive);
}
