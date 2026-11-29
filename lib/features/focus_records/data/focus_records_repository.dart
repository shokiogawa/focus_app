import 'package:shared_preferences/shared_preferences.dart';

class FocusRecordsRepository {
  FocusRecordsRepository(this.prefs) : records = prefs.getStringList('records') ?? [];
  final SharedPreferences prefs;
  final List<String> records;

  void add(int seconds) {
    if (seconds <= 0) return;
    records.add('${DateTime.now().toIso8601String()}|$seconds');
    prefs.setStringList('records', records);
  }
  int secondsSince(DateTime? cutoff){
    var sum=0;
    for(final r in records){
      final p=r.split('|');
      if(p.length!=2) continue;
      final date=DateTime.tryParse(p[0]);
      if(date!=null&&(cutoff==null||!date.isBefore(cutoff))) sum+=int.tryParse(p[1])??0;
    }
    return sum;
  }
  String fmt(int s)=>'${s~/3600}時間${s%3600~/60}分';

}
