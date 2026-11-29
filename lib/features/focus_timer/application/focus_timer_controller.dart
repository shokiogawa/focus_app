import 'dart:async';
import 'package:flutter/foundation.dart';

class FocusTimerController extends ChangeNotifier {
  FocusTimerController(this.onFinish);
  final void Function(int) onFinish;
  int minutes = 25;
  int remaining = 1500;
  DateTime? _started, _deadline;
  Timer? _timer;
  bool get running => _started != null;
  void select(int value) {
    if (running) return;
    minutes = value;
    remaining = value * 60;
    notifyListeners();
  }
  void toggle() {
    if (running) { finish(); return; }
    _started = DateTime.now();
    _deadline = _started!.add(Duration(minutes: minutes));
    remaining = minutes * 60;
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final left = (_deadline!.difference(DateTime.now()).inMilliseconds / 1000).ceil();
      if (left <= 0) {
        finish();
      } else if (left != remaining) {
        remaining = left;
        notifyListeners();
      }
    });
    notifyListeners();
  }
  void finish() {
    if (!running) return;
    final elapsed = DateTime.now().difference(_started!).inSeconds.clamp(0, minutes * 60).toInt();
    _timer?.cancel();
    _started = null;
    _deadline = null;
    remaining = minutes * 60;
    onFinish(elapsed);
    notifyListeners();
  }
  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
}
