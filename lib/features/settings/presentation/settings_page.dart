import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key,required this.soundControls,required this.ownedCount,required this.complete});
  final Widget soundControls;
  final int ownedCount;
  final bool complete;
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Text('設定',style:Theme.of(context).textTheme.headlineMedium),
    soundControls,const Divider(),
    const ListTile(title:Text('外観'),subtitle:Text('ダークテーマ')),
    ListTile(title:const Text('購入済み風景（デモ）'),subtitle:Text('$ownedCount種類')),
    ListTile(title:const Text('広告'),subtitle:Text(complete?'解除済み':'表示あり')),
    const ListTile(title:Text('あの夏のつづき'),subtitle:Text('v0.1.0 サンプル')),
  ]);

}
