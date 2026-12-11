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
  test('scene totals persist and legacy records remain in overall totals', () async {
    final c = await testContainer({'records': ['2026-01-01T00:00:00|60', '2026-01-01T00:00:00|1800|2']});
    final controller = c.read(focusRecordsProvider.notifier);
    controller.add(1799, scene: 2);
    controller.add(60, scene: 0);
    expect(c.read(focusRecordsProvider).sceneSeconds, {2: 3599, 0: 60});
    controller.add(1, scene: 2);
    final state = c.read(focusRecordsProvider);
    expect(state.sceneSeconds, {2: 3600, 0: 60});
    expect(state.totalSeconds, 3720);
    expect(state.history.first.duration, '0時間0分');
    expect(() => state.sceneSeconds.clear(), throwsUnsupportedError);
    expect(c.read(focusRecordsRepositoryProvider).records.last.endsWith('|1|2'), isTrue);
  });
  test('invalid periods leave state unchanged', () async {
    final c = await testContainer();
    final before = c.read(focusRecordsProvider);
    final controller = c.read(focusRecordsProvider.notifier);
    controller.selectPeriod(-1);
    controller.selectPeriod(3);
    expect(c.read(focusRecordsProvider), before);
  });
  test('analysis combines date, title and tag conditions and includes the end day', () async {
    final c = await testContainer({'records': ['2026-01-10T09:00:00|60']});
    final controller = c.read(focusRecordsProvider.notifier);
    controller.add(3600, sessionStart: DateTime(2026, 1, 9, 23, 59),
        details: (title: 'Math review', tags: ['School']));
    controller.add(1200, sessionStart: DateTime(2026, 1, 10, 23, 59),
        details: (title: 'Math review', tags: ['School', 'Review']));
    controller.add(600, sessionStart: DateTime(2026, 1, 11),
        details: (title: 'Math review', tags: ['School']));
    controller.add(180, sessionStart: DateTime(2026, 1, 10, 12),
        details: (title: 'Reading', tags: ['School']));
    controller.add(300, sessionStart: DateTime(2026, 1, 10, 13),
        details: (title: 'Math practice', tags: ['Private']));

    controller.filterAnalysis(
      (start: DateTime(2026, 1, 10), end: DateTime(2026, 1, 10)),
      'MATH',
      '#school',
    );
    final state = c.read(focusRecordsProvider);
    expect(state.breakdown.titles, {'Math review': 1200});
    expect(state.breakdown.tags, {'School': 1200, 'Review': 1200});
    expect(state.totalSeconds, 5940);
    expect(state.history.length, 6);
  });
  test('tag picker matches a preset and its earlier names exactly', () async {
    final c = await testContainer();
    final controller = c.read(focusRecordsProvider.notifier);
    controller.add(60, sessionStart: DateTime(2026, 1, 10, 10),
        details: (title: 'Past session', tags: ['勉強', 'Study']));
    controller.add(120, sessionStart: DateTime(2026, 1, 10, 11),
        details: (title: 'New session', tags: ['focus:study']));
    controller.add(180, sessionStart: DateTime(2026, 1, 10, 12),
        details: (title: 'Custom session', tags: ['Study group']));

    final range = (start: DateTime(2026, 1, 10), end: DateTime(2026, 1, 10));
    controller.filterAnalysis(range, '', 'focus:study');
    final state = c.read(focusRecordsProvider);
    expect(state.breakdown.tags, {'focus:study': 180});
    expect(state.breakdown.titles.keys, unorderedEquals(['Past session', 'New session']));
    expect(state.tagOptions.where((tag) => tag == 'focus:study'), hasLength(1));
    expect(state.tagOptions, contains('Study group'));

    controller.filterAnalysis(range, '', 'Study group');
    expect(c.read(focusRecordsProvider).breakdown.tags, {'Study group': 180});
  });
  test('history shows at most 20 entries without losing total', () async {
    final c = await testContainer({'records': List.generate(21, (i) => '2026-01-01T00:00:00|60')});
    final s = c.read(focusRecordsProvider);
    expect(s.count, 21);
    expect(s.totalSeconds, 1260);
    expect(s.history.length, 20);
  });
}
