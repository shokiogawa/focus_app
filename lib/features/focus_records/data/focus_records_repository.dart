import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/focus_tag.dart';

typedef FocusDetails = ({String title, List<String> tags});
typedef FocusHistoryItem = ({String duration, String date, FocusDetails? details});

typedef FocusSession = ({DateTime started, int seconds, int? scene, FocusDetails? details});

typedef FocusTimeBreakdown = ({
  Map<String, int> titles,
  Map<String, int> tags,
});

class FocusRecordsRepository {
  FocusRecordsRepository(this.prefs) : records = prefs.getStringList('records') ?? [];
  final SharedPreferences prefs;
  final List<String> records;

  void add(int seconds, {int? scene, DateTime? sessionStart, FocusDetails? details}) {
    if (seconds <= 0) return;
    final timestamp = (sessionStart ?? DateTime.now()).toIso8601String();
    if (sessionStart != null && records.any((r) => r.split('|').first == timestamp)) return;
    records.add(_encode(timestamp, '$seconds', '${scene ?? ''}', details));
    prefs.setStringList('records', records);
  }

  /// Replaces the title and tags of the session that began at [sessionStart].
  void setDetails(DateTime sessionStart, FocusDetails details) {
    final timestamp = sessionStart.toIso8601String();
    final index = records.lastIndexWhere((r) => r.split('|').first == timestamp);
    if (index < 0) return;
    final parts = records[index].split('|');
    if (parts.length < 2 || parts.length > 4) return;
    records[index] = _encode(timestamp, parts[1], parts.length > 2 ? parts[2] : '', details);
    prefs.setStringList('records', records);
  }

  String _encode(String timestamp, String seconds, String scene, FocusDetails? details) {
    if (details != null && (details.title.isNotEmpty || details.tags.isNotEmpty)) {
      final metadata = Uri.encodeComponent(jsonEncode({
        'title': details.title,
        'tags': details.tags,
      }));
      return '$timestamp|$seconds|$scene|$metadata';
    }
    return '$timestamp|$seconds${scene.isEmpty ? '' : '|$scene'}';
  }
  int secondsSince(DateTime? cutoff){
    var sum=0;
    for(final r in records){
      final p=r.split('|');
      if (p.length < 2 || p.length > 4) continue;
      final date=DateTime.tryParse(p[0]);
      if(date!=null&&(cutoff==null||!date.isBefore(cutoff))) sum+=int.tryParse(p[1])??0;
    }
    return sum;
  }
  /// Valid saved sessions in the order they were recorded.
  List<FocusSession> get sessions {
    final result = <FocusSession>[];
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length < 2 || parts.length > 4) continue;
      final started = DateTime.tryParse(parts[0]);
      final seconds = int.tryParse(parts[1]);
      if (started == null || seconds == null || seconds <= 0) continue;
      result.add((
        started: started,
        seconds: seconds,
        scene: parts.length > 2 ? int.tryParse(parts[2]) : null,
        details: parts.length == 4 ? _readDetails(parts[3]) : null,
      ));
    }
    return List.unmodifiable(result);
  }
  Map<int, int> get sceneSeconds {
    final result = <int, int>{};
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length < 3 || parts.length > 4 || DateTime.tryParse(parts[0]) == null) continue;
      final scene = int.tryParse(parts[2]);
      final seconds = int.tryParse(parts[1]);
      if (scene == null || scene < 0 || seconds == null || seconds <= 0) continue;
      result[scene] = (result[scene] ?? 0) + seconds;
    }
    return Map.unmodifiable(result);
  }
  FocusTimeBreakdown breakdownSince(
    DateTime cutoff, {
    DateTime? endExclusive,
    String titleQuery = '',
    String tagQuery = '',
  }) {
    final titleNeedle = titleQuery.trim().toLowerCase();
    final tagNeedle = FocusTag.normalize(tagQuery).toLowerCase();
    final titles = <String, int>{};
    final tags = <String, int>{};
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length != 4) continue;
      final date = DateTime.tryParse(parts[0]);
      final seconds = int.tryParse(parts[1]);
      if (date == null || date.isBefore(cutoff) ||
          (endExclusive != null && !date.isBefore(endExclusive)) || seconds == null || seconds <= 0) {
        continue;
      }
      final details = _readDetails(parts[3]);
      if (details == null) continue;
      final title = details.title;
      if (!title.toLowerCase().contains(titleNeedle) ||
          (tagNeedle.isNotEmpty &&
              !details.tags.any((tag) => tag.toLowerCase() == tagNeedle))) {
        continue;
      }
      if (title.isNotEmpty) titles[title] = (titles[title] ?? 0) + seconds;
      for (final tag in details.tags.toSet()) {
        tags[tag] = (tags[tag] ?? 0) + seconds;
      }
    }
    return (titles: Map.unmodifiable(titles), tags: Map.unmodifiable(tags));
  }

  /// Totals by local calendar day, including days without matching sessions.
  Map<DateTime, int> dailyTotals(
    DateTime start,
    DateTime end, {
    String titleQuery = '',
    String tagQuery = '',
  }) {
    final first = start.toLocal();
    final last = end.toLocal();
    final firstDay = DateTime(first.year, first.month, first.day);
    final lastDay = DateTime(last.year, last.month, last.day);
    final totals = <DateTime, int>{};
    for (var day = firstDay; !day.isAfter(lastDay);
        day = DateTime(day.year, day.month, day.day + 1)) {
      totals[day] = 0;
    }
    final titleNeedle = titleQuery.trim().toLowerCase();
    final tagNeedle = FocusTag.normalize(tagQuery).toLowerCase();
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length < 2 || parts.length > 4) continue;
      final date = DateTime.tryParse(parts[0])?.toLocal();
      final seconds = int.tryParse(parts[1]);
      if (date == null || seconds == null || seconds <= 0) continue;
      final day = DateTime(date.year, date.month, date.day);
      final previous = totals[day];
      if (previous == null) continue;
      if (titleNeedle.isNotEmpty || tagNeedle.isNotEmpty) {
        final details = parts.length == 4 ? _readDetails(parts[3]) : null;
        if (details == null ||
            !details.title.toLowerCase().contains(titleNeedle) ||
            (tagNeedle.isNotEmpty &&
                !details.tags.any((tag) => tag.toLowerCase() == tagNeedle))) {
          continue;
        }
      }
      totals[day] = previous + seconds;
    }
    return Map.unmodifiable(totals);
  }

  Set<String> get savedTags {
    final result = <String>{};
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length != 4) continue;
      final details = _readDetails(parts[3]);
      if (details != null) result.addAll(details.tags);
    }
    return Set.unmodifiable(result);
  }

  List<FocusHistoryItem> get history => List.unmodifiable(
    records.reversed.take(20).map((record) {
      final parts = record.split('|');
      return (
        duration: fmt(parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0),
        date: parts.first.split('T').first,
        details: parts.length == 4 ? _readDetails(parts[3]) : null,
      );
    }),
  );

  FocusDetails? _readDetails(String value) {
    try {
      final data = jsonDecode(Uri.decodeComponent(value)) as Map<String, dynamic>;
      return (title: data['title'] as String, tags: List<String>.unmodifiable(
        (data['tags'] as List).cast<String>().map(FocusTag.normalize)
            .where((tag) => tag.isNotEmpty).toSet(),
      ));
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  String fmt(int s)=>'${s~/3600}時間${s%3600~/60}分';

}
