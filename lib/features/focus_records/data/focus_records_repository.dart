import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

typedef FocusDetails = ({String title, List<String> tags});
typedef FocusHistoryItem = ({String duration, String date, FocusDetails? details});

class FocusRecordsRepository {
  FocusRecordsRepository(this.prefs) : records = prefs.getStringList('records') ?? [];
  final SharedPreferences prefs;
  final List<String> records;

  void add(int seconds, {int? scene, DateTime? sessionStart, FocusDetails? details}) {
    if (seconds <= 0) return;
    final timestamp = (sessionStart ?? DateTime.now()).toIso8601String();
    if (sessionStart != null && records.any((r) => r.split('|').first == timestamp)) return;
    if (details != null && (details.title.isNotEmpty || details.tags.isNotEmpty)) {
      final metadata = Uri.encodeComponent(jsonEncode({
        'title': details.title,
        'tags': details.tags,
      }));
      records.add('$timestamp|$seconds|${scene ?? ''}|$metadata');
    } else {
      records.add('$timestamp|$seconds${scene == null ? '' : '|$scene'}');
    }
    prefs.setStringList('records', records);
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
      return (title: data['title'] as String, tags: List<String>.unmodifiable(data['tags'] as List));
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
