import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/preferences_provider.dart';
import '../../focus_records/application/focus_records_controller.dart';

typedef FocusTimerState = ({int minutes, int remaining, bool running});
final focusTimerProvider = NotifierProvider<FocusTimerController, FocusTimerState>(FocusTimerController.new);
final focusClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class FocusTimerController extends Notifier<FocusTimerState> {
  DateTime? _started, _deadline;
  int? _scene;
  Timer? _timer;
  static const _key = 'active_focus_session_v1';
  DateTime _now() => ref.read(focusClockProvider)();

  @override
  FocusTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    final prefs = ref.watch(preferencesProvider);
    final saved = prefs.getString(_key)?.split('|');
    if (saved != null && saved.length == 3) {
      final started = DateTime.tryParse(saved[0]);
      final minutes = int.tryParse(saved[1]);
      if (started != null && minutes != null && minutes > 0) {
        _started = started;
        _deadline = started.add(Duration(minutes: minutes));
        _scene = int.tryParse(saved[2]);
        _schedule();
        return (minutes: minutes, remaining: _left(minutes), running: true);
      }
    }
    return (minutes: 25, remaining: 1500, running: false);
  }

  int _left(int minutes) => (_deadline!.difference(_now()).inMilliseconds / 1000).ceil().clamp(0, minutes * 60).toInt();

  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => refresh());
  }

  void refresh() {
    if (!state.running) return;
    final left = _left(state.minutes);
    if (left == 0) {
      finish();
    } else if (left != state.remaining) {
      state = (minutes: state.minutes, remaining: left, running: true);
    }
  }

  void select(int value) {
    if (state.running || value <= 0) return;
    state = (minutes: value, remaining: value * 60, running: false);
  }

  void toggle({int? scene}) {
    if (state.running) { finish(); return; }
    final minutes = state.minutes;
    _scene = scene;
    _started = _now();
    _deadline = _started!.add(Duration(minutes: minutes));
    unawaited(ref.read(preferencesProvider).setString(_key, '${_started!.toIso8601String()}|$minutes|${scene ?? ''}'));
    state = (minutes: minutes, remaining: minutes * 60, running: true);
    _schedule();
  }

  void finish() {
    if (!state.running) return;
    final minutes = state.minutes;
    final started = _started!;
    final elapsed = _now().difference(started).inSeconds.clamp(0, minutes * 60).toInt();
    final scene = _scene;
    _timer?.cancel();
    _started = null;
    _deadline = null;
    _scene = null;
    state = (minutes: minutes, remaining: minutes * 60, running: false);
    ref.read(focusRecordsProvider.notifier).add(elapsed, scene: scene, sessionStart: started);
    unawaited(ref.read(preferencesProvider).remove(_key));
  }
}
