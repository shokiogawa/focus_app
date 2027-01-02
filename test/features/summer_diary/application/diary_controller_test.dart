import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/focus_records/application/focus_records_controller.dart';
import 'package:focus_app/features/summer_diary/application/diary_controller.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('existing records become pages and invalid ones are skipped', () async {
    final c = await testContainer({'records': [
      '2026-08-01T09:00:00|60', '2026-08-02T09:00:00|1800|2', '2026-08-03T09:00:00|60|99', 'broken',
    ]});
    final pages = c.read(diaryProvider);
    expect(pages.map((p) => p.scene), [null, 2, null]);
    expect(pages.map((p) => p.seconds), [60, 1800, 60]);
  });

  test('new sessions and notes update the page', () async {
    final c = await testContainer();
    expect(c.read(diaryProvider), isEmpty);
    final day = DateTime(2026, 8, 1);
    c.read(focusRecordsProvider.notifier).add(1500, scene: 1,
        sessionStart: DateTime(2026, 8, 1, 9), details: (title: 'Math', tags: const []));
    expect(c.read(diaryProvider).single.titles, ['Math']);
    c.read(diaryProvider.notifier).saveNote(day, 'done');
    expect(c.read(diaryProvider).single.note, 'done');
    c.read(focusRecordsProvider.notifier).add(60, scene: 1, sessionStart: DateTime(2026, 8, 1, 10));
    final page = c.read(diaryProvider).single;
    expect(page.sessions, 2);
    expect(page.note, 'done');
  });
}
