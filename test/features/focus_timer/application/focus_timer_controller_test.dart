import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/core/providers/preferences_provider.dart';
import 'package:focus_app/features/focus_timer/application/focus_timer_controller.dart';
import 'package:focus_app/features/focus_records/application/focus_records_controller.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('initial timer is 25 minutes and stopped', () async {
    final c = await testContainer();
    expect(c.read(focusTimerProvider), (minutes: 25, remaining: 1500, running: false, paused: false, pomodoro: false, resting: false, breakMinutes: 5, completion: 0));
  });
  test('selection changes duration and rejects nonpositive values', () async {
    final c = await testContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.select(45);
    timer.select(0);
    timer.select(-1);
    expect(c.read(focusTimerProvider), (minutes: 45, remaining: 2700, running: false, paused: false, pomodoro: false, resting: false, breakMinutes: 5, completion: 0));
  });
  test('running timer cannot change duration and finish resets it', () async {
    final c = await testContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.select(15);
    timer.toggle();
    timer.select(60);
    expect(c.read(focusTimerProvider), (minutes: 15, remaining: 900, running: true, paused: false, pomodoro: false, resting: false, breakMinutes: 5, completion: 0));
    timer.finish();
    expect(c.read(focusTimerProvider), (minutes: 15, remaining: 900, running: false, paused: false, pomodoro: false, resting: false, breakMinutes: 5, completion: 0));
  });
  test('pause excludes waiting time and resumes countdown', () async {
    final c = await testContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.select(10);
    timer.toggle(scene: 0);
    timer.pauseOrResume();
    expect(c.read(focusTimerProvider).paused, isTrue);
    final remaining = c.read(focusTimerProvider).remaining;
    timer.refresh();
    expect(c.read(focusTimerProvider).remaining, remaining);
    timer.pauseOrResume();
    expect(c.read(focusTimerProvider).paused, isFalse);
    timer.finish();
  });
  test('pomodoro and break duration can be configured', () async {
    final c = await testContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.setPomodoro(true);
    timer.selectBreak(7);
    timer.select(37);
    expect(c.read(focusTimerProvider).pomodoro, isTrue);
    expect(c.read(focusTimerProvider).breakMinutes, 7);
    expect(c.read(focusTimerProvider).remaining, 2220);
  });
  test('finish while stopped does not create records', () async {
    final c = await testContainer();
    c.read(focusTimerProvider.notifier).finish();
    expect(c.read(focusRecordsProvider).count, 0);
  });
  test('restores expired session and records it only once', () async {
    final started = DateTime.now().subtract(const Duration(hours: 2));
    final c = await testContainer();
    final prefs = c.read(preferencesProvider);
    await prefs.setString('active_focus_session_v1', '${started.toIso8601String()}|60|2');
    final timer = c.read(focusTimerProvider.notifier);
    expect(c.read(focusTimerProvider).running, isTrue);
    timer.refresh();
    timer.refresh();
    timer.finish();
    expect(c.read(focusRecordsProvider).sceneSeconds[2], 3600);
    expect(c.read(focusRecordsProvider).count, 1);
    expect(prefs.getString('active_focus_session_v1'), isNull);
  });
  test('restored focus details are saved with the completed session', () async {
    final started = DateTime.now().subtract(const Duration(minutes: 2));
    final c = await testContainer();
    final prefs = c.read(preferencesProvider);
    await prefs.setString('active_focus_session_v1', jsonEncode({
      'started': started.toIso8601String(),
      'deadline': started.add(const Duration(minutes: 1)).toIso8601String(),
      'scene': 2,
      'minutes': 1,
      'remaining': 60,
      'paused': false,
      'pomodoro': false,
      'resting': false,
      'breakMinutes': 5,
      'title': '数学 | 復習',
      'tags': ['勉強', '数学'],
    }));

    c.read(focusTimerProvider.notifier).refresh();
    final records = c.read(focusRecordsProvider);
    expect(records.sceneSeconds, {2: 60});
    expect(records.history.single.details?.title, '数学 | 復習');
    expect(records.history.single.details?.tags, ['focus:study', '数学']);
  });
  test('restored running timer uses deadline rather than tick count', () async {
    final c = await testContainer();
    final prefs = c.read(preferencesProvider);
    await prefs.setString('active_focus_session_v1', '${DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String()}|25|1');
    final timer = c.read(focusTimerProvider.notifier);
    timer.refresh();
    expect(c.read(focusTimerProvider).remaining, inInclusiveRange(1198, 1200));
  });
}
