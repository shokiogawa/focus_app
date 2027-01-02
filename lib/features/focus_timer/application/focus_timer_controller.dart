import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/preferences_provider.dart';
import '../../focus_records/application/focus_records_controller.dart';

import '../../focus_records/data/focus_records_repository.dart';
import '../../settings/application/sound_settings_controller.dart';
import '../../summer_map/application/scene_controller.dart';
import '../data/timer_notifications.dart';
import 'pending_focus_details.dart';

typedef FocusTimerState = ({int minutes, int remaining, bool running, bool paused, bool pomodoro, bool resting, int breakMinutes, int completion});
final focusTimerProvider = NotifierProvider<FocusTimerController, FocusTimerState>(FocusTimerController.new);
/// Overridden with the platform implementation in main.dart.
final timerNotificationsProvider = Provider<TimerNotifications>((ref) => const NoTimerNotifications());
final focusClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class FocusTimerController extends Notifier<FocusTimerState> {
  DateTime? _started, _deadline;
  int? _scene;
  FocusDetails? _details;
  Timer? _timer;
  static const _key = 'active_focus_session_v1';
  DateTime _now() => ref.read(focusClockProvider)();
  FocusTimerState _make({int minutes = 25, int? remaining, bool running = false, bool paused = false, bool pomodoro = false, bool resting = false, int breakMinutes = 5, int completion = 0}) =>
    (minutes: minutes, remaining: remaining ?? (resting ? breakMinutes : minutes) * 60, running: running, paused: paused, pomodoro: pomodoro, resting: resting, breakMinutes: breakMinutes, completion: completion);

  @override
  FocusTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    final prefs = ref.watch(preferencesProvider);
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        if (raw.startsWith('{')) {
          final data = jsonDecode(raw) as Map<String, dynamic>;
          _started = DateTime.parse(data['started'] as String);
          _deadline = DateTime.tryParse(data['deadline'] as String? ?? '');
          _scene = data['scene'] as int?;
          final title = data['title'] as String?;
          final tags = data['tags'] as List?;
          if (title != null && tags != null) {
            _details = (title: title, tags: List<String>.unmodifiable(tags));
          }
          final paused = data['paused'] as bool;
          final minutes = data['minutes'] as int;
          final rest = data['resting'] as bool;
          final breaks = data['breakMinutes'] as int;
          final left = paused ? data['remaining'] as int : _left((rest ? breaks : minutes) * 60);
          if (!paused) _schedule();
          return _make(minutes: minutes, remaining: left, running: true, paused: paused, pomodoro: data['pomodoro'] as bool, resting: rest, breakMinutes: breaks);
        }
        final saved = raw.split('|');
        if (saved.length == 3) {
          final started = DateTime.tryParse(saved[0]);
          final minutes = int.tryParse(saved[1]);
          if (started != null && minutes != null && minutes > 0) {
            _started = started;
            _deadline = started.add(Duration(minutes: minutes));
            _scene = int.tryParse(saved[2]);
            _schedule();
            return _make(minutes: minutes, remaining: _left(minutes * 60), running: true);
          }
        }
      } catch (_) {
        _started = null;
        _deadline = null;
        _scene = null;
        _details = null;
      }
    }
    return _make(minutes: (prefs.getInt('focus_minutes') ?? 25).clamp(1, 180).toInt(), breakMinutes: (prefs.getInt('break_minutes') ?? 5).clamp(1, 60).toInt(), pomodoro: prefs.getBool('pomodoro_mode') ?? false);
  }

  int get _duration => (state.resting ? state.breakMinutes : state.minutes) * 60;
  int _left(int max) => (_deadline!.difference(_now()).inMilliseconds / 1000).ceil().clamp(0, max).toInt();
  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => refresh());
  }
  void _save() {
    unawaited(ref.read(preferencesProvider).setString(_key, jsonEncode({
      'started': _started!.toIso8601String(), 'deadline': _deadline?.toIso8601String(), 'scene': _scene,
      'title': _details?.title, 'tags': _details?.tags,
      'minutes': state.minutes, 'remaining': state.remaining, 'paused': state.paused, 'pomodoro': state.pomodoro,
      'resting': state.resting, 'breakMinutes': state.breakMinutes,
    })));
  }
  void _settings({int? minutes, int? breaks, bool? pomodoro}) {
    if (state.running) return;
    state = _make(minutes: minutes ?? state.minutes, breakMinutes: breaks ?? state.breakMinutes, pomodoro: pomodoro ?? state.pomodoro, completion: state.completion);
    final prefs = ref.read(preferencesProvider);
    unawaited(prefs.setInt('focus_minutes', state.minutes));
    unawaited(prefs.setInt('break_minutes', state.breakMinutes));
    unawaited(prefs.setBool('pomodoro_mode', state.pomodoro));
  }
  void select(int value) { if (value >= 1 && value <= 180) _settings(minutes: value); }
  void selectBreak(int value) { if (value >= 1 && value <= 60) _settings(breaks: value); }
  void setPomodoro(bool value) => _settings(pomodoro: value);

  void refresh() {
    if (!state.running || state.paused) return;
    final left = _left(_duration);
    if (left == 0) {
      _end(natural: true);
    } else if (left != state.remaining) {
      state = _make(minutes: state.minutes, remaining: left, running: true, pomodoro: state.pomodoro, resting: state.resting, breakMinutes: state.breakMinutes, completion: state.completion);
    }
  }
  void _notifyAtDeadline() => unawaited(ref.read(timerNotificationsProvider).schedule(_deadline!, resting: state.resting));
  void _cancelNotification() => unawaited(ref.read(timerNotificationsProvider).cancel());

  /// Starts the waiting focus session or break in one step.
  void start() {
    if (state.running) return;
    final focusing = !state.resting;
    toggle(scene: ref.read(sceneProvider).selected);
    if (focusing && ref.read(soundSettingsProvider).autoPlay) {
      ref.read(sceneProvider.notifier).setPlaying(true);
    }
  }
  void toggle({int? scene}) {
    if (state.running) { finish(); return; }
    _scene = scene;
    _details = null;
    _started = _now();
    _deadline = _started!.add(Duration(seconds: _duration));
    state = _make(minutes: state.minutes, running: true, pomodoro: state.pomodoro, resting: state.resting, breakMinutes: state.breakMinutes, completion: state.completion);
    _save();
    _schedule();
    _notifyAtDeadline();
  }
  void pauseOrResume() {
    if (!state.running) return;
    if (state.paused) {
      _deadline = _now().add(Duration(seconds: state.remaining));
      state = _make(minutes: state.minutes, remaining: state.remaining, running: true, pomodoro: state.pomodoro, resting: state.resting, breakMinutes: state.breakMinutes, completion: state.completion);
      _schedule();
      _notifyAtDeadline();
    } else {
      final left = _left(_duration);
      if (left == 0) { _end(natural: true); return; }
      _timer?.cancel();
      _cancelNotification();
      _deadline = null;
      state = _make(minutes: state.minutes, remaining: left, running: true, paused: true, pomodoro: state.pomodoro, resting: state.resting, breakMinutes: state.breakMinutes, completion: state.completion);
    }
    _save();
  }
  void finish() { if (state.running) _end(natural: false); }
  void _end({required bool natural}) {
    final old = state;
    final elapsed = _duration - (old.paused ? old.remaining : _left(_duration));
    final started = _started!;
    final scene = _scene;
    final details = _details;
    _timer?.cancel();
    // A natural end keeps the alert that is arriving at this moment.
    if (!natural) _cancelNotification();
    _started = null;
    _deadline = null;
    _scene = null;
    _details = null;
    state = _make(minutes: old.minutes, pomodoro: old.pomodoro, resting: natural && old.pomodoro && !old.resting, breakMinutes: old.breakMinutes, completion: old.completion + (natural ? 1 : 0));
    if (!old.resting) ref.read(focusRecordsProvider.notifier).add(elapsed, scene: scene, sessionStart: started, details: details);
    unawaited(ref.read(preferencesProvider).remove(_key));
    if (!old.resting && details == null && elapsed > 0) {
      ref.read(pendingFocusDetailsProvider.notifier).offer((started: started, seconds: elapsed, completed: natural));
    }
  }
}
