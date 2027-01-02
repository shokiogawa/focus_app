import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/core/providers/preferences_provider.dart';
import 'package:focus_app/features/focus_records/application/focus_records_controller.dart';
import 'package:focus_app/features/focus_timer/application/focus_timer_controller.dart';
import 'package:focus_app/features/focus_timer/application/pending_focus_details.dart';
import 'package:focus_app/features/focus_timer/data/timer_notifications.dart';
import 'package:focus_app/features/settings/application/sound_settings_controller.dart';
import 'package:focus_app/features/summer_diary/application/diary_controller.dart';
import 'package:focus_app/features/summer_map/application/scene_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNotifications implements TimerNotifications {
  final log = <String>[];

  @override
  Future<void> schedule(DateTime at, {required bool resting}) async =>
      log.add('${resting ? 'break' : 'focus'} ${at.toIso8601String()}');

  @override
  Future<void> cancel() async => log.add('cancel');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  late FakeNotifications alerts;

  Future<ProviderContainer> setUpContainer() async {
    now = DateTime(2026, 8, 1, 9);
    alerts = FakeNotifications();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      focusClockProvider.overrideWithValue(() => now),
      timerNotificationsProvider.overrideWithValue(alerts),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('one start runs the timer and sound, unless sound is turned off', () async {
    final c = await setUpContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.start();
    expect(c.read(focusTimerProvider).running, isTrue);
    expect(c.read(sceneProvider).playing, isTrue);
    timer.finish();
    c.read(sceneProvider.notifier).setPlaying(false);
    c.read(soundSettingsProvider.notifier).setAutoPlay(false);
    timer.start();
    expect(c.read(focusTimerProvider).running, isTrue);
    expect(c.read(sceneProvider).playing, isFalse);
    timer.finish();
  });

  test('the alert follows start, pause, resume and manual stop', () async {
    final c = await setUpContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.start();
    now = DateTime(2026, 8, 1, 9, 10);
    timer.pauseOrResume();
    now = DateTime(2026, 8, 1, 9, 30);
    timer.pauseOrResume();
    timer.finish();
    expect(alerts.log, [
      'focus 2026-08-01T09:25:00.000', 'cancel',
      'focus 2026-08-01T09:45:00.000', 'cancel',
    ]);
  });

  test('a natural end keeps its alert and the break schedules its own', () async {
    final c = await setUpContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.setPomodoro(true);
    timer.start();
    now = DateTime(2026, 8, 1, 9, 25);
    timer.refresh();
    expect(alerts.log, ['focus 2026-08-01T09:25:00.000']);
    timer.start();
    expect(alerts.log.last, 'break 2026-08-01T09:30:00.000');
    timer.finish();
  });

  test('details added after the session update records and the diary', () async {
    final c = await setUpContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.start();
    now = DateTime(2026, 8, 1, 9, 25);
    timer.refresh();
    final pending = c.read(pendingFocusDetailsProvider)!;
    expect(pending, (started: DateTime(2026, 8, 1, 9), seconds: 1500, completed: true));
    expect(c.read(diaryProvider).single.titles, isEmpty);
    c.read(focusRecordsProvider.notifier).setDetails(pending.started, (title: 'Math | 1', tags: ['focus:study']));
    final records = c.read(focusRecordsProvider);
    expect(records.count, 1);
    expect(records.sceneSeconds, {0: 1500});
    expect(records.history.single.details?.title, 'Math | 1');
    expect(c.read(diaryProvider).single.titles, ['Math | 1']);
  });

  test('breaks and very short stops do not ask for details', () async {
    final c = await setUpContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.start();
    now = now.add(const Duration(seconds: 59));
    timer.finish();
    expect(c.read(pendingFocusDetailsProvider), isNull);
    expect(c.read(focusRecordsProvider).count, 1);
    timer.start();
    now = now.add(const Duration(seconds: 60));
    timer.finish();
    expect(c.read(pendingFocusDetailsProvider)?.completed, isFalse);
  });

  test('setting details for an unknown session changes nothing', () async {
    final c = await setUpContainer();
    c.read(focusRecordsProvider.notifier).setDetails(DateTime(2026), (title: 'x', tags: const []));
    expect(c.read(focusRecordsProvider).count, 0);
  });
}
