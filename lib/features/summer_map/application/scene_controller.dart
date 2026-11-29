import 'package:flutter/foundation.dart';
import '../domain/scene.dart';
class SceneController extends ChangeNotifier {
  SceneController({required this.totalSeconds,required this.owned});
  final int Function() totalSeconds;
  final Set<int> Function() owned;
  int selected = 5;
  bool playing = true, immersive = false;
  bool unlocked(int i) => scenes[i].paid ? owned().contains(i) : totalSeconds() >= scenes[i].hours * 3600;
  void choose(int i) {
    if (!unlocked(i)) return;
    selected = i;
    playing = true;
    notifyListeners();
  }
  void step(int direction) {
    final list = List.generate(scenes.length, (i) => i).where(unlocked).toList();
    choose(list[(list.indexOf(selected) + direction + list.length) % list.length]);
  }
  void togglePlay() { playing = !playing; notifyListeners(); }
  void toggleImmersive() { immersive = !immersive; notifyListeners(); }
}
