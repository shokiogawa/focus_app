import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/ad_placeholder.dart';
import '../data/focus_records_repository.dart';

class FocusRecordsPage extends StatelessWidget {
  const FocusRecordsPage({super.key,required this.period,required this.onPeriod,required this.totalLabel,required this.periodLabel,required this.count,required this.history,required this.complete});
  final int period, count;
  final ValueChanged<int> onPeriod;
  final String totalLabel, periodLabel;
  final List<FocusHistoryItem> history;
  final bool complete;
  @override
  Widget build(BuildContext context){
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text(tr(context, '集中記録'),style:Theme.of(context).textTheme.headlineMedium),
      Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr(context, '累計集中時間')),Text(bilingual(context, totalLabel, totalLabel.replaceAll('時間', ' h ').replaceAll('分', ' min')),style:Theme.of(context).textTheme.headlineMedium),Text(bilingual(context, '累計 $count 回', '$count sessions'))]))),
      SegmentedButton<int>(segments:[ButtonSegment(value:0,label:Text(tr(context, '日間'))),ButtonSegment(value:1,label:Text(tr(context, '週間'))),ButtonSegment(value:2,label:Text(tr(context, '月間')))],selected:{period},onSelectionChanged:(s)=>onPeriod(s.first)),
      const SizedBox(height:20),Text(bilingual(context, periodLabel, periodLabel.replaceAll('時間', ' h ').replaceAll('分', ' min')),style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:12),
      for (final record in history)
        _FocusHistoryTile(record: record),
      AdPlaceholder(hidden:complete),
    ]);
  }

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
      subtitle: Text([
        record.date,
        if (title.isNotEmpty) duration,
        if (tags.isNotEmpty) tags.map((tag) => '#$tag').join('  '),
      ].join(' · ')),
    );
  }
}
