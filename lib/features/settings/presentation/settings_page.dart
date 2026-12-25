import 'package:flutter/services.dart';

import '../../audio/data/audio_diagnostics.dart';
import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key,required this.soundControls});
  final Widget soundControls;
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Text(tr(context, '設定'),style:Theme.of(context).textTheme.headlineMedium),
    soundControls,const Divider(),
    if (AudioDiagnostics.enabled)
      ListTile(
        title: Text(bilingual(context, '音声の診断ログをコピー', 'Copy audio diagnostic log')),
        subtitle: Text(bilingual(context, 'テスト版のみ。自動送信はしません', 'Test build only. Nothing is sent automatically.')),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: AudioDiagnostics.shared.snapshot));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(bilingual(context, '診断ログをコピーしました', 'Diagnostic log copied')),
          ));
        },
      ),
    ListTile(title:Text(tr(context, '外観')),subtitle:Text(tr(context, 'ダークテーマ'))),
    ExpansionTile(
      title: Text(bilingual(context, '使用素材', 'Audio credits')),
      children: const [
        Padding(
          padding: EdgeInsets.all(16),
          child: SelectableText(
            'Dream Culture — Kevin MacLeod\n'
            'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1300046\n\n'
            'Somewhere Sunny (ver 2) — Kevin MacLeod\n'
            'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100567\n\n'
            'Tanna japonensis v01 — Σ64 (excerpted and mixed / 抜粋・ミックス)\n'
            'https://commons.wikimedia.org/wiki/File:Tanna_japonensis_v01.ogg\n\n'
            'CC BY 4.0\nhttps://creativecommons.org/licenses/by/4.0/',
          ),
        ),
      ],
    ),
    ListTile(title:Text(tr(context, 'あの夏のつづき')),subtitle:const Text('v1.0.0')),
  ]);

}
