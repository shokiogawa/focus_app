import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/ad_placeholder.dart';
class FocusRecordsPage extends StatelessWidget {
  const FocusRecordsPage({super.key,required this.period,required this.onPeriod,required this.totalLabel,required this.periodLabel,required this.count,required this.history,required this.complete});
  final int period, count;
  final ValueChanged<int> onPeriod;
  final String totalLabel, periodLabel;
  final List<({String duration,String date})> history;
  final bool complete;
  @override
  Widget build(BuildContext context){
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text('集中記録',style:Theme.of(context).textTheme.headlineMedium),
      Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('累計集中時間'),Text(totalLabel,style:Theme.of(context).textTheme.headlineMedium),Text('累計 $count 回')]))),
      SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('日間')),ButtonSegment(value:1,label:Text('週間')),ButtonSegment(value:2,label:Text('月間'))],selected:{period},onSelectionChanged:(s)=>onPeriod(s.first)),
      const SizedBox(height:20),Text(periodLabel,style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:12),
      for(final r in history) ListTile(leading:const Icon(Icons.history),title:Text(r.duration),subtitle:Text(r.date)),
      AdPlaceholder(hidden:complete),
    ]);
  }

}
