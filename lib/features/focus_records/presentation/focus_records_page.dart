import '../../../core/localization/strings.dart';
import '../../../core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/ad_placeholder.dart';
import '../application/focus_records_controller.dart';
import '../data/focus_records_repository.dart';
import 'focus_tag_chips.dart';

class FocusRecordsPage extends StatelessWidget {
  const FocusRecordsPage({super.key,required this.period,required this.onPeriod,required this.totalLabel,required this.periodLabel,required this.count,required this.history,required this.breakdown,required this.dailyTotals,required this.dates,required this.titleQuery,required this.tagQuery,required this.tagOptions,required this.onFilter,required this.complete});
  final int period, count;
  final ValueChanged<int> onPeriod;
  final String totalLabel, periodLabel;
  final List<FocusHistoryItem> history;
  final FocusTimeBreakdown breakdown;
  final Map<DateTime, int> dailyTotals;
  final DateTimeRangeFilter? dates;
  final String titleQuery, tagQuery;
  final List<String> tagOptions;
  final void Function(DateTimeRangeFilter?, String, String) onFilter;
  final bool complete;
  @override
  Widget build(BuildContext context){
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text(tr(context, '集中記録'),style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(switch (period) {
                0 => bilingual(context, '今日の集中時間', 'Focus today'),
                2 => bilingual(context, '今月の集中時間', 'Focus this month'),
                _ => bilingual(context, '今週の集中時間', 'Focus this week'),
              }),
              Text(
                bilingual(context, periodLabel, periodLabel.replaceAll('時間', ' h ').replaceAll('分', ' min')),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                bilingual(context, '累計 $totalLabel · $count 回',
                    'All time: ${totalLabel.replaceAll('時間', ' h ').replaceAll('分', ' min')} · $count sessions'),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      SegmentedButton<int>(
        segments: [
          ButtonSegment(value: 0, label: Text(tr(context, '日間'))),
          ButtonSegment(value: 1, label: Text(tr(context, '週間'))),
          ButtonSegment(value: 2, label: Text(tr(context, '月間'))),
        ],
        selected: {period},
        onSelectionChanged: (selection) => onPeriod(selection.first),
      ),
      const SizedBox(height: 8),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(bilingual(context, '集中時間の分析', 'Focus time analysis')),
        trailing: OutlinedButton.icon(
          icon: const Icon(Icons.filter_list),
          label: Text(bilingual(context, '検索条件', 'Filters')),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => _AnalysisFilters(
              dates: dates, title: titleQuery, tag: tagQuery, tagOptions: tagOptions, onApply: onFilter,
            ),
          ),
        ),
      ),
      if (dates != null || titleQuery.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text([
            if (dates case final range?)
              '${MaterialLocalizations.of(context).formatShortDate(range.start)} – ${MaterialLocalizations.of(context).formatShortDate(range.end)}',
            if (titleQuery.isNotEmpty) titleQuery,
          ].join(' · ')),
        ),
      if (tagQuery.isNotEmpty)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: InputChip(
            avatar: Icon(focusTagIcon(tagQuery), size: 18),
            label: Text(focusTagLabel(context, tagQuery)),
            onDeleted: () => onFilter(dates, titleQuery, ''),
            deleteButtonTooltipMessage: bilingual(context, 'タグの絞り込みを解除', 'Clear tag filter'),
          ),
        ),
      _DailyFocusChart(totals: dailyTotals),
      if (breakdown.titles.isEmpty && breakdown.tags.isEmpty)
        Text(bilingual(context, '条件に一致するタイトル・タグ付きの記録はありません。', 'No titled or tagged sessions match.')),
      if (breakdown.titles.isNotEmpty)
        _FocusTimeSection(
          title: bilingual(context, 'タイトル別', 'By title'),
          totals: breakdown.titles,
        ),
      if (breakdown.tags.isNotEmpty)
        _FocusTimeSection(
          title: bilingual(context, 'タグ別', 'By tag'),
          totals: breakdown.tags,
          showTagIcons: true,
          selectedTag: tagQuery,
          onTagSelected: (tag) => onFilter(dates, titleQuery, tag == tagQuery ? '' : tag),
          help: bilingual(context, '複数タグの集中時間は各タグに計上されます。', 'A session with several tags counts toward each tag.'),
        ),
      for (final record in history)
        _FocusHistoryTile(record: record),
      AdPlaceholder(hidden:complete),
    ]);
  }

}

class _DailyFocusChart extends StatelessWidget {
  const _DailyFocusChart({required this.totals});

  final Map<DateTime, int> totals;

  @override
  Widget build(BuildContext context) {
    final days = totals.entries.toList(growable: false);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final maxSeconds = days.fold(0, (max, day) => day.value > max ? day.value : max);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const plotHeight = 104.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bilingual(context, '日付別の集中時間', 'Focus time by date'),
              style: theme.textTheme.titleMedium,
            ),
            if (totals.containsKey(today)) ...[
              const SizedBox(height: 6),
              Text(
                bilingual(context, '今日 · ${_dailyDuration(context, totals[today]!)}', 'Today · ${_dailyDuration(context, totals[today]!)}'),
                style: theme.textTheme.labelMedium?.copyWith(color: AppTheme.sunrise),
              ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              height: plotHeight + 64,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final visible = days.length < 7 ? days.length : 7;
                  final barWidth = (constraints.maxWidth /
                          (visible == 0 ? 1 : visible))
                      .clamp(42.0, 88.0)
                      .toDouble();
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemExtent: barWidth,
                    itemCount: days.length,
                    itemBuilder: (context, index) {
                      final entry = days[index];
                      final day = entry.key;
                      final seconds = entry.value;
                      final date = '${day.month}/${day.day}';
                      final isToday = day == today;
                      final amount = _dailyDuration(context, seconds);
                      final barColor = isToday ? AppTheme.sunrise : colors.primary;
                      final height = maxSeconds == 0
                          ? 0.0
                          : plotHeight * (seconds / maxSeconds);
                      return Tooltip(
                        message: '${MaterialLocalizations.of(context).formatCompactDate(day)}: $amount',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(
                                height: 24,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(amount, style: theme.textTheme.bodySmall?.copyWith(color: isToday ? barColor : colors.onSurface)),
                                ),
                              ),
                              SizedBox(
                                height: height,
                                width: 20,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                  ),
                                ),
                              ),
                              Divider(height: 1, color: colors.outlineVariant),
                              const SizedBox(height: 4),
                              SizedBox(
                                height: 24,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(date, style: theme.textTheme.labelSmall?.copyWith(
                                    decoration: isToday ? TextDecoration.underline : null,
                                    decorationColor: isToday ? barColor : null,
                                  )),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _dailyDuration(BuildContext context, int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = seconds % 3600 ~/ 60;
  if (hours > 0) return '${hours}h ${minutes}m';
  if (seconds > 0 && seconds < 60) {
    return bilingual(context, '$seconds秒', '${seconds}s');
  }
  return bilingual(context, '$minutes分', '${minutes}m');
}

class _FocusHistoryTile extends StatelessWidget {
  const _FocusHistoryTile({required this.record});
  final FocusHistoryItem record;

  @override
  Widget build(BuildContext context) {
    final duration = bilingual(context, record.duration,
        record.duration.replaceAll('時間', ' h ').replaceAll('分', ' min'));
    final details = record.details;
    final title = details?.title ?? '';
    final tags = details?.tags ?? const <String>[];
    return ListTile(
      leading: const Icon(Icons.history),
      title: Text(title.isEmpty ? duration : title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([record.date, if (title.isNotEmpty) duration].join(' · ')),
          if (tags.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (final tag in tags)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(focusTagIcon(tag), size: 14),
                      const SizedBox(width: 4),
                      Flexible(child: Text(focusTagLabel(context, tag))),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _FocusTimeSection extends StatelessWidget {
  const _FocusTimeSection({required this.title, required this.totals, this.help, this.showTagIcons = false, this.selectedTag, this.onTagSelected});

  final String title;
  final Map<String, int> totals;
  final String? help;
  final bool showTagIcons;
  final String? selectedTag;
  final ValueChanged<String>? onTagSelected;

  @override
  Widget build(BuildContext context) {
    final entries = totals.entries.toList()
      ..sort((a, b) {
        final byDuration = b.value.compareTo(a.value);
        return byDuration == 0 ? a.key.compareTo(b.key) : byDuration;
      });
    final maxSeconds = entries.isEmpty ? 0 : entries.first.value;
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(title: Text(title), subtitle: help == null ? null : Text(help!)),
          for (final entry in entries)
            ListTile(
              dense: true,
              selected: selectedTag == entry.key,
              onTap: onTagSelected == null ? null : () => onTagSelected!(entry.key),
              leading: showTagIcons ? Icon(focusTagIcon(entry.key)) : null,
              title: Text(showTagIcons ? focusTagLabel(context, entry.key) : entry.key),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: maxSeconds > 0
                        ? (entry.value / maxSeconds).clamp(0.0, 1.0).toDouble()
                        : 0,
                    minHeight: 8,
                    trackGap: 0,
                    stopIndicatorRadius: 0,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: colors.surfaceContainerHighest,
                    color: colors.primary,
                  ),
                ),
              ),
              trailing: Text(_duration(context, entry.value)),
            ),
        ],
      ),
    );
  }

  String _duration(BuildContext context, int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = seconds % 3600 ~/ 60;
    if (seconds < 60) return bilingual(context, '$seconds秒', '$seconds s');
    return bilingual(context, '$hours時間$minutes分', '$hours h $minutes min');
  }
}

class _AnalysisFilters extends StatefulWidget {
  const _AnalysisFilters({
    required this.dates, required this.title, required this.tag, required this.tagOptions, required this.onApply,
  });
  final DateTimeRangeFilter? dates;
  final String title, tag;
  final List<String> tagOptions;
  final void Function(DateTimeRangeFilter?, String, String) onApply;

  @override
  State<_AnalysisFilters> createState() => _AnalysisFiltersState();
}

class _AnalysisFiltersState extends State<_AnalysisFilters> {
  late DateTimeRangeFilter? _dates = widget.dates;
  late String _title = widget.title;
  late String _tag = widget.tag;

  Future<void> _chooseDates() async {
    final dates = _dates;
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      initialDateRange: dates == null ? null : DateTimeRange(start: dates.start, end: dates.end),
    );
    if (mounted && selected != null) {
      setState(() => _dates = (start: selected.start, end: selected.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = MaterialLocalizations.of(context);
    final dates = _dates;
    return AlertDialog(
      title: Text(bilingual(context, '分析の検索条件', 'Analysis filters')),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton(
            onPressed: _chooseDates,
            child: Text(dates == null
                ? bilingual(context, '開始日と終了日を選択', 'Choose start and end dates')
                : '${dateFormat.formatShortDate(dates.start)} – ${dateFormat.formatShortDate(dates.end)}'),
          ),
          TextFormField(
            initialValue: _title,
            onChanged: (value) => _title = value,
            decoration: InputDecoration(labelText: bilingual(context, 'タイトルで検索', 'Search titles')),
          ),
          const SizedBox(height: 12),
          Text(bilingual(context, 'タグで絞り込む', 'Filter by tag')),
          FocusTagChips(
            tags: widget.tagOptions,
            selected: {_tag},
            onToggle: (tag) => setState(() => _tag = _tag == tag ? '' : tag),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onApply(null, '', '');
            Navigator.of(context).pop();
          },
          child: Text(bilingual(context, '条件をクリア', 'Clear filters')),
        ),
        FilledButton(
          onPressed: () {
            widget.onApply(_dates, _title.trim(), _tag.trim());
            Navigator.of(context).pop();
          },
          child: Text(bilingual(context, '適用', 'Apply')),
        ),
      ],
    );
  }
}
