import 'package:flutter_test/flutter_test.dart';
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
}
