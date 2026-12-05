import 'package:material_ui/material_ui.dart';
import '../../summer_map/domain/scene.dart';
import '../../audio/application/bgm_controller.dart';
import 'scene_motion_background.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.motion, required this.bgmStatus, required this.scene, required this.immersive, required this.playing, required this.onImmersive, required this.onPlay, required this.step, required this.minutes, required this.remaining, required this.running, required this.onMinutes, required this.onTimer, required this.soundControls});
  final BgmStatus bgmStatus;
  final int scene, minutes, remaining;
  final bool immersive, playing, running, motion;
  final VoidCallback onImmersive, onPlay, onTimer;
  final ValueChanged<int> step, onMinutes;
  final Widget soundControls;

  String get clock => '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
    SceneMotionBackground(scene: scenes[scene], enabled: motion),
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
              Text(scenes[scene].title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(scenes[scene].sound),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(onPressed: running ? null : () => step(-1), icon: const Icon(Icons.skip_previous)),
                IconButton.filled(onPressed: bgmStatus == BgmStatus.unavailable ? null : onPlay, icon: Icon(playing ? Icons.pause : Icons.play_arrow)),
                IconButton(onPressed: running ? null : () => step(1), icon: const Icon(Icons.skip_next)),
                IconButton(tooltip: 'サウンド設定', icon: const Icon(Icons.tune), onPressed: () => showModalBottomSheet<void>(
                  context: context, builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: SingleChildScrollView(child: soundControls))),
                )),
              ]),
              Text(switch (bgmStatus) {
                BgmStatus.loading => 'BGM 読み込み中',
                BgmStatus.unavailable => 'BGM 素材準備中',
                BgmStatus.ready => 'BGM 再生準備完了',
                BgmStatus.playing => 'BGM 再生中',
                BgmStatus.paused => 'BGM 一時停止中',
                BgmStatus.error => 'BGM 再生エラー',
              }, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              const Text('集中タイマー'),
              Text(clock, style: Theme.of(context).textTheme.displayMedium),
              DropdownButton<int>(value: minutes, items: [15, 25, 30, 45, 60].map((v) => DropdownMenuItem(value: v, child: Text('$v分'))).toList(), onChanged: running ? null : (v) { if (v != null) onMinutes(v); }),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: onTimer, child: Text(running ? '集中を終了' : '集中を始める'))),
            ]),
          ),
        );
      })),
    SafeArea(child: Align(alignment: Alignment.topRight, child: IconButton(
      tooltip: immersive ? '操作を表示' : '没入モード',
      onPressed: onImmersive,
      icon: Icon(immersive ? Icons.fullscreen_exit : Icons.fullscreen, color: Colors.white),
    ))),
  ]);
}
