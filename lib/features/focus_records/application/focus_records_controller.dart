import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/preferences_provider.dart';
import '../data/focus_records_repository.dart';

typedef FocusRecordsState = ({int period, int totalSeconds, Map<int, int> sceneSeconds, int count, String totalLabel, String periodLabel, List<({String duration,String date})> history});
final focusRecordsRepositoryProvider = Provider<FocusRecordsRepository>((ref) => FocusRecordsRepository(ref.watch(preferencesProvider)));
final focusRecordsProvider = NotifierProvider<FocusRecordsController, FocusRecordsState>(FocusRecordsController.new);

class FocusRecordsController extends Notifier<FocusRecordsState> {
  @override
  FocusRecordsState build() => _snapshot(ref.watch(focusRecordsRepositoryProvider), 1);

  FocusRecordsState _snapshot(FocusRecordsRepository repository, int period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = [today, today.subtract(Duration(days: today.weekday - 1)), DateTime(now.year, now.month)][period];
    final total = repository.secondsSince(null);
    return (period: period, totalSeconds: total, sceneSeconds: repository.sceneSeconds, count: repository.records.length,
      totalLabel: repository.fmt(total), periodLabel: repository.fmt(repository.secondsSince(start)),
      history: List.unmodifiable(repository.records.reversed.take(20).map((r) => (duration: repository.fmt(int.tryParse(r.split('|').length > 1 ? r.split('|')[1] : '') ?? 0), date: r.split('|').first.split('T').first))));
  }
  void selectPeriod(int value) {
    if (value < 0 || value > 2) return;
    state = _snapshot(ref.read(focusRecordsRepositoryProvider), value);
  }
  void add(int seconds, {int? scene, DateTime? sessionStart}) {
    final repository = ref.read(focusRecordsRepositoryProvider);
    repository.add(seconds, scene: scene, sessionStart: sessionStart);
    state = _snapshot(repository, state.period);
  }
}
