import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/summer_diary/domain/diary_entry.dart';

DiarySession session(DateTime started, int seconds, {int? scene, String title = ''}) =>
    (started: started, seconds: seconds, scene: scene, title: title);

void main() {
  test('sessions are grouped by day with the newest page first', () {
    final pages = buildDiary([
      session(DateTime(2026, 8, 1, 23, 59), 600, scene: 1),
      session(DateTime(2026, 8, 2, 0, 1), 300, scene: 2),
      session(DateTime(2026, 8, 1, 9), 60, scene: 0),
      session(DateTime(2026, 8, 3), 0, scene: 0),
    ], {'2026-08-01': 'memo'});
    expect(pages.map((p) => p.day), [DateTime(2026, 8, 2), DateTime(2026, 8, 1)]);
    expect(pages.last.seconds, 660);
    expect(pages.last.sessions, 2);
    expect(pages.last.note, 'memo');
    expect(pages.first.note, isEmpty);
    expect(() => pages.clear(), throwsUnsupportedError);
  });

  test('picture uses the longest total scene and the first one on a tie', () {
    final day = DateTime(2026, 8, 1, 9);
    expect(buildDiary([
      session(day, 500, scene: 0), session(day, 300, scene: 3), session(day, 300, scene: 3),
    ], {}).single.scene, 3);
    expect(buildDiary([
      session(day, 300, scene: 4), session(day, 300, scene: 1),
    ], {}).single.scene, 4);
    expect(buildDiary([session(day, 300)], {}).single.scene, isNull);
  });

  test('titles are unique and empty titles are omitted', () {
    final day = DateTime(2026, 8, 1, 9);
    final page = buildDiary([
      session(day, 60, title: 'Math'), session(day, 60), session(day, 60, title: 'Math'),
    ], {}).single;
    expect(page.titles, ['Math']);
  });

  test('stamps change at 25 and 60 minutes', () {
    DiaryStamp stamp(int seconds) =>
        buildDiary([session(DateTime(2026, 8, 1), seconds)], {}).single.stamp;
    expect(stamp(1499), DiaryStamp.none);
    expect(stamp(1500), DiaryStamp.good);
    expect(stamp(3599), DiaryStamp.good);
    expect(stamp(3600), DiaryStamp.excellent);
  });
}
