typedef DiarySession = ({DateTime started, int seconds, int? scene, String title});

enum DiaryStamp { none, good, excellent }

/// One diary page. All sessions started on the same local day share a page.
class DiaryEntry {
  const DiaryEntry({
    required this.day,
    required this.seconds,
    required this.sessions,
    required this.scene,
    required this.titles,
    required this.note,
  });

  final DateTime day;
  final int seconds, sessions;

  /// The scene with the longest focus time, or null if none was recorded.
  final int? scene;
  final List<String> titles;
  final String note;

  DiaryStamp get stamp => seconds >= 3600
      ? DiaryStamp.excellent
      : seconds >= 1500
          ? DiaryStamp.good
          : DiaryStamp.none;
}

String diaryDayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

/// Builds pages from saved sessions, newest day first.
List<DiaryEntry> buildDiary(Iterable<DiarySession> sessions, Map<String, String> notes) {
  final days = <DateTime, List<DiarySession>>{};
  for (final session in sessions) {
    if (session.seconds <= 0) continue;
    final local = session.started.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    days.putIfAbsent(day, () => []).add(session);
  }
  final ordered = days.keys.toList()..sort((a, b) => b.compareTo(a));
  return List.unmodifiable(ordered.map((day) {
    final items = days[day]!;
    final byScene = <int, int>{};
    final titles = <String>{};
    var total = 0;
    for (final item in items) {
      total += item.seconds;
      if (item.scene case final scene?) {
        byScene[scene] = (byScene[scene] ?? 0) + item.seconds;
      }
      if (item.title.isNotEmpty) titles.add(item.title);
    }
    int? main;
    for (final entry in byScene.entries) {
      if (main == null || entry.value > byScene[main]!) main = entry.key;
    }
    return DiaryEntry(
      day: day,
      seconds: total,
      sessions: items.length,
      scene: main,
      titles: List.unmodifiable(titles),
      note: notes[diaryDayKey(day)] ?? '',
    );
  }));
}
