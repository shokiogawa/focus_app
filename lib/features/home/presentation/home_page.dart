import 'package:material_ui/material_ui.dart';
import '../../summer_map/domain/scene.dart';
import '../../audio/application/bgm_controller.dart';
import '../../summer_map/presentation/scene_artwork.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.bgmStatus, required this.scene, required this.immersive, required this.playing, required this.onImmersive, required this.onPlay, required this.step, required this.minutes, required this.remaining, required this.running, required this.onMinutes, required this.onTimer, required this.soundControls});
  final BgmStatus bgmStatus;
  final int scene, minutes, remaining;
  final bool immersive, playing, running;
  final VoidCallback onImmersive, onPlay, onTimer;
  final ValueChanged<int> step, onMinutes;
  final Widget soundControls;
  Widget scenery(int i) => SizedBox(
    height: immersive ? 480 : 330,
    width: double.infinity,
    child: SceneArtwork(scene: scenes[i], fit: BoxFit.contain),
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
          IconButton.filled(onPressed:bgmStatus == BgmStatus.unavailable ? null : onPlay,icon:Icon(playing?Icons.pause:Icons.play_arrow)),
          IconButton(onPressed:()=>step(1),icon:const Icon(Icons.skip_next)),
        ]),
        Center(child: Text(switch (bgmStatus) {
          BgmStatus.loading => 'BGM 読み込み中',
          BgmStatus.unavailable => 'BGM 素材準備中',
          BgmStatus.ready => 'BGM 再生準備完了',
          BgmStatus.playing => 'BGM 再生中',
          BgmStatus.paused => 'BGM 一時停止中',
          BgmStatus.error => 'BGM 再生エラー',
        }, style: Theme.of(context).textTheme.bodySmall)),
        ExpansionTile(title:const Text('サウンド設定'),children:[soundControls]),
        const Divider(),
        Row(children:[const Expanded(child:Text('集中タイマー')),DropdownButton<int>(value:minutes,items:[15,25,30,45,60].map((v)=>DropdownMenuItem(value:v,child:Text('$v分'))).toList(),onChanged:running?null:(v){if(v!=null)onMinutes(v);})]),
        Row(children:[Expanded(child:Text('${(remaining~/60).toString().padLeft(2,'0')}:${(remaining%60).toString().padLeft(2,'0')}',style:Theme.of(context).textTheme.headlineMedium)),FilledButton(onPressed:onTimer,child:Text(!running?'集中を始める':'集中を終了'))]),
      ]
    ])),
  ]);

}
