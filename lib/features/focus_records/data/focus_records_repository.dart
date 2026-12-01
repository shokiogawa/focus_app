import 'package:shared_preferences/shared_preferences.dart';

class FocusRecordsRepository {
  FocusRecordsRepository(this.prefs) : records = prefs.getStringList('records') ?? [];
  final SharedPreferences prefs;
  final List<String> records;

  void add(int seconds, {int? scene, DateTime? sessionStart}) {
    if (seconds <= 0) return;
    final timestamp = (sessionStart ?? DateTime.now()).toIso8601String();
    if (sessionStart != null && records.any((r) => r.split('|').first == timestamp)) return;
    records.add('$timestamp|$seconds${scene == null ? '' : '|$scene'}');
    prefs.setStringList('records', records);
  }
  int secondsSince(DateTime? cutoff){
    var sum=0;
    for(final r in records){
      final p=r.split('|');
      if(p.length!=2 && p.length!=3) continue;
      final date=DateTime.tryParse(p[0]);
      if(date!=null&&(cutoff==null||!date.isBefore(cutoff))) sum+=int.tryParse(p[1])??0;
    }
    return sum;
  }
  Map<int, int> get sceneSeconds {
    final result = <int, int>{};
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length != 3 || DateTime.tryParse(parts[0]) == null) continue;
      final scene = int.tryParse(parts[2]);
      final seconds = int.tryParse(parts[1]);
      if (scene == null || scene < 0 || seconds == null || seconds <= 0) continue;
      result[scene] = (result[scene] ?? 0) + seconds;
    }
    return Map.unmodifiable(result);
  }
  String fmt(int s)=>'${s~/3600}時間${s%3600~/60}分';

}
