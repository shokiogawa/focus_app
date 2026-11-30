import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../focus_records/application/focus_records_controller.dart';

typedef FocusTimerState = ({int minutes, int remaining, bool running});
final focusTimerProvider = NotifierProvider<FocusTimerController, FocusTimerState>(FocusTimerController.new);

class FocusTimerController extends Notifier<FocusTimerState> {
  DateTime? _started, _deadline;
  int? _scene;
  Timer? _timer;
  @override
  FocusTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    return (minutes: 25, remaining: 1500, running: false);
  }
  void select(int value) {
    if (state.running || value <= 0) return;
    state = (minutes: value, remaining: value * 60, running: false);
  }
  void toggle({int? scene}) {
    if (state.running) { finish(); return; }
    final minutes = state.minutes;
    _scene = scene;
    _started = DateTime.now();
    _deadline = _started!.add(Duration(minutes: minutes));
    state = (minutes: minutes, remaining: minutes * 60, running: true);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final left = (_deadline!.difference(DateTime.now()).inMilliseconds / 1000).ceil();
      if (left <= 0) {
        finish();
      } else if (left != state.remaining) {
        state = (minutes: minutes, remaining: left, running: true);
      }
    });
  }
  void finish() {
    if (!state.running) return;
    final minutes = state.minutes;
    final elapsed = DateTime.now().difference(_started!).inSeconds.clamp(0, minutes * 60).toInt();
    _timer?.cancel();
    _started = null;
    _deadline = null;
    state = (minutes: minutes, remaining: minutes * 60, running: false);
    ref.read(focusRecordsProvider.notifier).add(elapsed, scene: _scene);
    _scene = null;
  }
}
