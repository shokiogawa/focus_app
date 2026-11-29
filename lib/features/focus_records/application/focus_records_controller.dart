import 'package:flutter/foundation.dart';
import '../data/focus_records_repository.dart';
class FocusRecordsController extends ChangeNotifier {
  FocusRecordsController(this.repository);
  final FocusRecordsRepository repository;
  int period = 1;
  int get totalSeconds => repository.secondsSince(null);
  int get count => repository.records.length;
  String get totalLabel => repository.fmt(totalSeconds);
  String get periodLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = [today, today.subtract(Duration(days: today.weekday - 1)), DateTime(now.year, now.month)][period];
    return repository.fmt(repository.secondsSince(start));
  }
  List<({String duration,String date})> get history => repository.records.reversed.take(20).map((r) => (duration: repository.fmt(int.tryParse(r.split('|').last) ?? 0), date: r.split('|').first.split('T').first)).toList();
  void selectPeriod(int value) { period = value; notifyListeners(); }
  void add(int seconds) { repository.add(seconds); notifyListeners(); }
}
