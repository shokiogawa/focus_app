import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
import '../application/focus_records_controller.dart';
import '../data/focus_records_repository.dart';

class FocusRecordsPage extends StatelessWidget {
  const FocusRecordsPage({super.key,required this.period,required this.onPeriod,required this.totalLabel,required this.periodLabel,required this.count,required this.history,required this.breakdown,required this.dates,required this.titleQuery,required this.tagQuery,required this.onFilter,this.banner});
  final int period, count;
  final ValueChanged<int> onPeriod;
  final String totalLabel, periodLabel;
  final List<FocusHistoryItem> history;
  final FocusTimeBreakdown breakdown;
  final DateTimeRangeFilter? dates;
  final String titleQuery, tagQuery;
  final void Function(DateTimeRangeFilter?, String, String) onFilter;
  final Widget? banner;
