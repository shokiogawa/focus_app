import 'package:material_ui/material_ui.dart';
import '../domain/scene.dart';
import 'scene_artwork.dart';
import '../../../shared/widgets/ad_placeholder.dart';
class SummerMapPage extends StatelessWidget {
  const SummerMapPage({super.key,required this.filter,required this.onFilter,required this.unlocked,required this.choose,required this.purchase,required this.complete});
  final int filter;
  final ValueChanged<int> onFilter, choose, purchase;
  final bool Function(int) unlocked;
  final bool complete;
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    Text('夏めぐり',style:Theme.of(context).textTheme.headlineMedium),
    Text('${List.generate(scenes.length,(i)=>i).where(unlocked).length} / ${scenes.length} 風景解放'),
    const SizedBox(height:12),
    SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('すべて')),ButtonSegment(value:1,label:Text('日常')),ButtonSegment(value:2,label:Text('特別な夏'))],selected:{filter},onSelectionChanged:(s)=>onFilter(s.first)),
    for(int i=0;i<scenes.length;i++) if(filter==0||(filter==1&&!scenes[i].paid)||(filter==2&&scenes[i].paid))
      Card(child:ListTile(leading:ClipRRect(borderRadius:BorderRadius.circular(8),child:SizedBox(width:72,height:48,child:SceneArtwork(scene:scenes[i]))),title:Text(scenes[i].title),subtitle:Text(unlocked(i)?'解放済み':scenes[i].paid?'480円・買い切り':'累計${scenes[i].hours}時間で解放'),trailing:Icon(unlocked(i)?Icons.chevron_right:Icons.lock_outline),onTap:unlocked(i)?()=>choose(i):scenes[i].paid?()=>purchase(i):null)),
    if(!complete) Card(child:ListTile(title:const Text('特別な夏 コンプリートセット'),subtitle:const Text('3風景＋広告解除・980円'),onTap:()=>purchase(6))),
    AdPlaceholder(hidden:complete),
  ]);

}
