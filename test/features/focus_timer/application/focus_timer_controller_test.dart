import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/core/providers/preferences_provider.dart';
import 'package:focus_app/features/focus_timer/application/focus_timer_controller.dart';
import 'package:focus_app/features/focus_records/application/focus_records_controller.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('initial timer is 25 minutes and stopped', () async {
    final c = await testContainer();
    expect(c.read(focusTimerProvider), (minutes: 25, remaining: 1500, running: false));
  });
  test('selection changes duration and rejects nonpositive values', () async {
    final c = await testContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.select(45);
    timer.select(0);
    timer.select(-1);
    expect(c.read(focusTimerProvider), (minutes: 45, remaining: 2700, running: false));
  });
  test('running timer cannot change duration and finish resets it', () async {
    final c = await testContainer();
    final timer = c.read(focusTimerProvider.notifier);
    timer.select(15);
    timer.toggle();
    timer.select(60);
    expect(c.read(focusTimerProvider), (minutes: 15, remaining: 900, running: true));
    timer.finish();
    expect(c.read(focusTimerProvider), (minutes: 15, remaining: 900, running: false));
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
  test('restored running timer uses deadline rather than tick count', () async {
    final c = await testContainer();
    final prefs = c.read(preferencesProvider);
    await prefs.setString('active_focus_session_v1', '${DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String()}|25|1');
    final timer = c.read(focusTimerProvider.notifier);
    timer.refresh();
    expect(c.read(focusTimerProvider).remaining, inInclusiveRange(1198, 1200));
  });
}
