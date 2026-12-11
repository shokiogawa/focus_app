import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key,required this.soundControls,required this.ownedCount,required this.complete, this.showAdPrivacyOptions = false, this.onAdPrivacyOptions});
  final Widget soundControls;
  final int ownedCount;
  final bool complete;
  final bool showAdPrivacyOptions;
  final VoidCallback? onAdPrivacyOptions;
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Text(tr(context, '設定'),style:Theme.of(context).textTheme.headlineMedium),
    soundControls,const Divider(),
    ListTile(title:Text(tr(context, '外観')),subtitle:Text(tr(context, 'ダークテーマ'))),
    ListTile(title:Text(tr(context, '購入済み風景（デモ）')),subtitle:Text(bilingual(context, '$ownedCount種類', '$ownedCount scenes'))),
    ListTile(title:Text(tr(context, '広告')),subtitle:Text(complete?tr(context, '解除済み'):tr(context, '表示あり'))),
    if (showAdPrivacyOptions)
      ListTile(
        title: Text(bilingual(context, '広告のプライバシー設定', 'Ad privacy options')),
        enabled: onAdPrivacyOptions != null,
        onTap: onAdPrivacyOptions,
      ),
    ListTile(title:Text(tr(context, 'あの夏のつづき')),subtitle:Text(tr(context, 'v0.1.0 サンプル'))),
  ]);

}
