import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/focus_records/application/focus_records_controller.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('records update totals, history and selected period', () async {
    final c = await testContainer();
    final controller = c.read(focusRecordsProvider.notifier);
    controller.selectPeriod(0);
    controller.add(60);
    controller.add(120);
    controller.add(0);
    final s = c.read(focusRecordsProvider);
    expect(s.totalSeconds, 180);
    expect(s.count, 2);
    expect(s.totalLabel, '0時間3分');
    expect(s.period, 0);
    expect(s.history.map((r) => r.duration), ['0時間2分', '0時間1分']);
    expect(() => s.history.clear(), throwsUnsupportedError);
  });
  test('invalid periods leave state unchanged', () async {
    final c = await testContainer();
    final before = c.read(focusRecordsProvider);
    final controller = c.read(focusRecordsProvider.notifier);
    controller.selectPeriod(-1);
    controller.selectPeriod(3);
    expect(c.read(focusRecordsProvider), before);
  });
  test('history shows at most 20 entries without losing total', () async {
    final c = await testContainer({'records': List.generate(21, (i) => '2026-01-01T00:00:00|60')});
    final s = c.read(focusRecordsProvider);
    expect(s.count, 21);
    expect(s.totalSeconds, 1260);
    expect(s.history.length, 20);
  });
}
