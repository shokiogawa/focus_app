import 'package:material_ui/material_ui.dart';
import '../../summer_map/domain/scene.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.scene, required this.immersive, required this.playing, required this.onImmersive, required this.onPlay, required this.step, required this.minutes, required this.remaining, required this.running, required this.onMinutes, required this.onTimer, required this.soundControls});
  final int scene, minutes, remaining;
  final bool immersive, playing, running;
  final VoidCallback onImmersive, onPlay, onTimer;
  final ValueChanged<int> step, onMinutes;
  final Widget soundControls;
  Widget scenery(int i)=>Container(
    height:immersive?480:330,
    width:double.infinity,
    decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:i>=5?[const Color(0xff13263e),const Color(0xff34443c)]:[const Color(0xff486b83),const Color(0xff34443c)])),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Icon(scenes[i].icon,size:92,color:const Color(0xffa7bfa9)),
      const SizedBox(height:16),Text(scenes[i].location),
      const Text('風景素材準備中',style:TextStyle(color:Colors.white54)),
    ]),
  );
  @override
  Widget build(BuildContext context)=>ListView(children:[
    scenery(scene),
    Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(scenes[scene].title,style:Theme.of(context).textTheme.headlineSmall)),IconButton(onPressed:onImmersive,icon:Icon(immersive?Icons.fullscreen_exit:Icons.fullscreen))]),
      Text(scenes[scene].sound),
      if(!immersive)...[
        Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          IconButton(onPressed:()=>step(-1),icon:const Icon(Icons.skip_previous)),
          IconButton.filled(onPressed:onPlay,icon:Icon(playing?Icons.pause:Icons.play_arrow)),
          IconButton(onPressed:()=>step(1),icon:const Icon(Icons.skip_next)),
        ]),
        ExpansionTile(title:const Text('サウンド設定'),children:[soundControls]),
        const Divider(),
        Row(children:[const Expanded(child:Text('集中タイマー')),DropdownButton<int>(value:minutes,items:[15,25,30,45,60].map((v)=>DropdownMenuItem(value:v,child:Text('$v分'))).toList(),onChanged:running?null:(v){if(v!=null)onMinutes(v);})]),
        Row(children:[Expanded(child:Text('${(remaining~/60).toString().padLeft(2,'0')}:${(remaining%60).toString().padLeft(2,'0')}',style:Theme.of(context).textTheme.headlineMedium)),FilledButton(onPressed:onTimer,child:Text(!running?'集中を始める':'集中を終了'))]),
      ]
    ])),
  ]);

}
