import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
import '../../summer_map/domain/scene.dart';
import '../../audio/application/bgm_controller.dart';
import '../../summer_map/presentation/scene_artwork.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.bgmStatus, required this.scene, required this.immersive, required this.playing, required this.onImmersive, required this.onPlay, required this.minutes, required this.remaining, required this.running, required this.onMinutes, required this.onTimer, required this.soundControls, required this.unlocked, required this.completed, required this.onMap, required this.onChoose});
  final BgmStatus bgmStatus;
  final int scene, minutes, remaining;
  final bool immersive, playing, running;
  final VoidCallback onImmersive, onPlay, onTimer;
  final ValueChanged<int> onMinutes;
  final Widget soundControls;
  final Set<int> unlocked, completed;
  final VoidCallback onMap;
  final ValueChanged<int> onChoose;

  String get clock => '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}';

  Widget _journey(BuildContext context) {
    final available = unlocked.toList()..sort();
    final before = available.where((i) => i < scene);
    final after = available.where((i) => i > scene);
    final previous = before.isEmpty ? null : before.last;
    final next = after.isEmpty ? (scene + 1 < scenes.length ? scene + 1 : null) : after.first;
    Widget destination(int? index, bool back) {
      return Expanded(child: TextButton(
        onPressed: index != null && unlocked.contains(index) && !running ? () => onChoose(index) : null,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(back ? Icons.chevron_left : Icons.chevron_right),
          Text(tr(context, back ? '前のエリア' : '次のエリア')),
          if (index != null) Text(tr(context, scenes[index].location), textAlign: TextAlign.center, maxLines: 2),
          if (index != null && !unlocked.contains(index)) const Icon(Icons.lock_outline, size: 14),
        ]),
      ));
    }
    return Card(child: Padding(padding: const EdgeInsets.all(8), child: Column(children: [
      Text('${tr(context, '現在地')} · ${scene + 1} / ${scenes.length} · ${tr(context, scenes[scene].location)}', textAlign: TextAlign.center),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < scenes.length; i++) Padding(padding: const EdgeInsets.all(3), child: Icon(
          i == scene ? Icons.radio_button_checked : completed.contains(i) ? Icons.check_circle : Icons.circle_outlined,
          size: 14, color: i == scene ? Theme.of(context).colorScheme.primary : completed.contains(i) ? Colors.lightGreen : Colors.white54)),
      ]),
      Row(children: [destination(previous, true), IconButton(tooltip: tr(context, 'マップ'), onPressed: onMap, icon: const Icon(Icons.map_outlined)), destination(next, false)]),
    ])));
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
    SceneArtwork(scene: scenes[scene], fit: BoxFit.cover),
    if (!immersive)
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0x55000000), Color(0x00000000), Color(0x990d1711), Color(0xdd141917)],
        stops: [0, 0.32, 0.68, 1],
      ))),
    if (!immersive)
      SafeArea(child: LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity).toDouble()),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text(tr(context, scenes[scene].title), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(tr(context, scenes[scene].sound)),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton.filled(onPressed: bgmStatus == BgmStatus.unavailable ? null : onPlay, icon: Icon(playing ? Icons.pause : Icons.play_arrow)),
                IconButton(tooltip: tr(context, 'サウンド設定'), icon: const Icon(Icons.tune), onPressed: () => showModalBottomSheet<void>(
                  context: context, builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: SingleChildScrollView(child: soundControls))),
                )),
              ]),
              _journey(context),
              Text(switch (bgmStatus) {
                BgmStatus.loading => tr(context, 'BGM 読み込み中'),
                BgmStatus.unavailable => tr(context, 'BGM 素材準備中'),
                BgmStatus.ready => tr(context, 'BGM 再生準備完了'),
                BgmStatus.playing => tr(context, 'BGM 再生中'),
                BgmStatus.paused => tr(context, 'BGM 一時停止中'),
                BgmStatus.error => tr(context, 'BGM 再生エラー'),
              }, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              Text(tr(context, '集中タイマー')),
              Text(clock, style: Theme.of(context).textTheme.displayMedium),
              DropdownButton<int>(value: minutes, items: [15, 25, 30, 45, 60].map((v) => DropdownMenuItem(value: v, child: Text(bilingual(context, '$v分', '$v min')))).toList(), onChanged: running ? null : (v) { if (v != null) onMinutes(v); }),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: onTimer, child: Text(running ? tr(context, '集中を終了') : tr(context, '集中を始める')))),
            ]),
          ),
        );
      })),
    SafeArea(child: Align(alignment: Alignment.topRight, child: IconButton(
      tooltip: immersive ? tr(context, '操作を表示') : tr(context, '没入モード'),
      onPressed: onImmersive,
      icon: Icon(immersive ? Icons.fullscreen_exit : Icons.fullscreen, color: Colors.white),
    ))),
  ]);
}
