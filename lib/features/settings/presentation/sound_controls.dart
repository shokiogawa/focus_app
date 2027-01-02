import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';

class SoundControls extends StatelessWidget {
  const SoundControls({super.key,required this.bgm,required this.ambient,required this.motion,required this.onBgm,required this.onAmbient,required this.onMotion,required this.autoPlay,required this.onAutoPlay});
  final double bgm, ambient;
  final bool motion, autoPlay;
  final ValueChanged<double> onBgm, onAmbient;
  final ValueChanged<bool> onMotion, onAutoPlay;
  Widget volume(String name,double value,ValueChanged<double> change)=>Row(children:[
    SizedBox(width:72,child:Text(name)),Expanded(child:Slider(value:value,onChanged:change)),Text('${(value*100).round()}%')
  ]);
  @override
  Widget build(BuildContext context)=>Column(children:[
    volume('BGM',bgm,onBgm),
    volume(tr(context, '環境音'),ambient,onAmbient),
    SwitchListTile(title:Text(bilingual(context, '集中を始めたら音を流す', 'Play sound when focus starts')),value:autoPlay,onChanged:onAutoPlay),
    SwitchListTile(title:Text(tr(context, '風景アニメーション')),value:motion,onChanged:onMotion),
  ]);
}
