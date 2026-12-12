import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/focus_records/data/focus_records_repository.dart';
import 'package:focus_app/core/providers/preferences_provider.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('sum includes cutoff and ignores malformed records', () async {
    final c = await testContainer({'records': [
      '2026-01-01T09:00:00|60', '2026-01-02T00:00:00|120',
      '2026-01-03T09:00:00|180', 'invalid', 'bad-date|999', '2026-01-03T09:00:00|bad',
    ]});
    final r = FocusRecordsRepository(c.read(preferencesProvider));
    expect(r.secondsSince(null), 360);
    expect(r.secondsSince(DateTime(2026, 1, 2)), 300);
  });
  test('only positive durations are saved and restored', () async {
    final c = await testContainer();
    final prefs = c.read(preferencesProvider);
    final r = FocusRecordsRepository(prefs);
    r.add(0);
    r.add(-1);
    r.add(125);
    expect(r.records.length, 1);
    expect(FocusRecordsRepository(prefs).secondsSince(null), 125);
  });
  test('daily totals combine sessions and preserve zero days', () async {
    final c = await testContainer({'records': [
      '2026-01-01T23:59:59|999', '2026-01-02T00:00:00|60',
      '2026-01-02T23:59:59|120', '2026-01-04T23:59:59|45',
      '2026-01-05T00:00:00|999', '2026-01-03T09:00:00|-3', 'bad|500',
    ]});
    final r = FocusRecordsRepository(c.read(preferencesProvider));
    final totals = r.dailyTotals(DateTime(2026, 1, 2), DateTime(2026, 1, 4));
    expect(totals.keys, [DateTime(2026, 1, 2), DateTime(2026, 1, 3), DateTime(2026, 1, 4)]);
    expect(totals.values, [180, 0, 45]);
  });

  test('daily totals filter title and tag without duplicating sessions', () async {
    final c = await testContainer();
    final r = FocusRecordsRepository(c.read(preferencesProvider));
    final day = DateTime(2026, 1, 2);
    r.add(300, sessionStart: day.add(const Duration(hours: 1)),
        details: (title: 'Read API', tags: ['work', 'study']));
    r.add(60, sessionStart: day.add(const Duration(hours: 2)));
    r.add(120, sessionStart: day.add(const Duration(hours: 3)),
        details: (title: 'Read API', tags: ['study']));
    expect(r.dailyTotals(day, day)[day], 480);
    expect(r.dailyTotals(day, day, titleQuery: ' API ', tagQuery: 'work')[day], 300);
    expect(r.dailyTotals(day, day, titleQuery: 'missing')[day], 0);
  });

  test('duration formatting truncates incomplete minutes', () async {
    final c = await testContainer();
    final r = FocusRecordsRepository(c.read(preferencesProvider));
    expect(r.fmt(0), '0時間0分');
    expect(r.fmt(3661), '1時間1分');
    expect(r.fmt(3599), '0時間59分');
  });
}
