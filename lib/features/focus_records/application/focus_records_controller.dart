import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/preferences_provider.dart';
import '../data/focus_records_repository.dart';
import '../domain/focus_tag.dart';

typedef DateTimeRangeFilter = ({DateTime start, DateTime end});

typedef FocusRecordsState = ({int period, int totalSeconds, Map<int, int> sceneSeconds, int count, String totalLabel, String periodLabel, List<FocusHistoryItem> history, FocusTimeBreakdown breakdown, Map<DateTime, int> dailyTotals, DateTimeRangeFilter? dates, String titleQuery, String tagQuery, List<String> tagOptions});
final focusRecordsRepositoryProvider = Provider<FocusRecordsRepository>((ref) => FocusRecordsRepository(ref.watch(preferencesProvider)));
final focusRecordsProvider = NotifierProvider<FocusRecordsController, FocusRecordsState>(FocusRecordsController.new);

class FocusRecordsController extends Notifier<FocusRecordsState> {
  DateTimeRangeFilter? _dates;
  String _titleQuery = '';
  String _tagQuery = '';

  @override
  FocusRecordsState build() => _snapshot(ref.watch(focusRecordsRepositoryProvider), 1);

  FocusRecordsState _snapshot(FocusRecordsRepository repository, int period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = [today, DateTime(now.year, now.month, now.day - now.weekday + 1), DateTime(now.year, now.month)][period];
    final total = repository.secondsSince(null);
    return (period: period, totalSeconds: total, sceneSeconds: repository.sceneSeconds, count: repository.records.length,
      totalLabel: repository.fmt(total), periodLabel: repository.fmt(repository.secondsSince(start)),
      history: repository.history,
      breakdown: repository.breakdownSince(
        _dates?.start ?? start,
        endExclusive: _dates == null ? null : DateTime(_dates!.end.year, _dates!.end.month, _dates!.end.day + 1),
        titleQuery: _titleQuery,
        tagQuery: _tagQuery,
      ),
      dailyTotals: repository.dailyTotals(
        _dates?.start ?? start,
        _dates?.end ?? today,
        titleQuery: _titleQuery,
        tagQuery: _tagQuery,
      ),
      dates: _dates, titleQuery: _titleQuery, tagQuery: _tagQuery,
      tagOptions: List.unmodifiable({
        ...FocusTag.values.map((tag) => tag.id),
        ...repository.savedTags,
      }),
    );
  }

  void filterAnalysis(DateTimeRangeFilter? dates, String title, String tag) {
    _dates = dates;
    _titleQuery = title;
    _tagQuery = FocusTag.normalize(tag);
    state = _snapshot(ref.read(focusRecordsRepositoryProvider), state.period);
  }
  void selectPeriod(int value) {
    if (value < 0 || value > 2) return;
    _dates = null;
    state = _snapshot(ref.read(focusRecordsRepositoryProvider), value);
  }
  void add(int seconds, {int? scene, DateTime? sessionStart, FocusDetails? details}) {
    final repository = ref.read(focusRecordsRepositoryProvider);
    repository.add(seconds, scene: scene, sessionStart: sessionStart, details: details);
    state = _snapshot(repository, state.period);
  }
  void setDetails(DateTime sessionStart, FocusDetails details) {
    final repository = ref.read(focusRecordsRepositoryProvider);
    repository.setDetails(sessionStart, details);
    state = _snapshot(repository, state.period);
  }
}
