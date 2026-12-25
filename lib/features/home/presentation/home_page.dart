import '../../../core/theme/app_theme.dart';
import '../../focus_records/data/focus_records_repository.dart';
import 'focus_details_dialog.dart';
import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
import '../../summer_map/domain/scene.dart';
import '../../audio/application/bgm_controller.dart';
import 'scene_motion_background.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.motion, required this.bgmStatus, required this.scene, required this.immersive, required this.playing, required this.onImmersive, required this.onPlay, required this.minutes, required this.remaining, required this.running, required this.onMinutes, required this.onTimer, required this.soundControls, required this.unlocked, required this.completed, required this.onMap, required this.onChoose, required this.paused, required this.pomodoro, required this.resting, required this.breakMinutes, required this.onPause, required this.onPomodoro, required this.onBreak});
  final BgmStatus bgmStatus;
  final int scene, minutes, remaining;
  final bool immersive, playing, running, paused, pomodoro, resting, motion;
  final int breakMinutes;
  final VoidCallback onPause;
  final ValueChanged<bool> onPomodoro;
  final ValueChanged<int> onBreak;
  final VoidCallback onImmersive, onPlay;
  final ValueChanged<FocusDetails?> onTimer;
  final ValueChanged<int> onMinutes;
  final Widget soundControls;
  final Set<int> unlocked, completed;
  final VoidCallback onMap;
  final ValueChanged<int> onChoose;

  String get clock => '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}';

  Future<void> _durationDialog(BuildContext context, bool rest) async {
    var value = rest ? breakMinutes : minutes;
    final max = rest ? 60 : 180;
    final result = await showDialog<int>(context: context, builder: (c) => StatefulBuilder(builder: (c, setState) => AlertDialog(
      title: Text(rest ? bilingual(c, '休憩時間', 'Break duration') : bilingual(c, '集中時間', 'Focus duration')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(bilingual(c, '$value分', '$value min')),
        Slider(value: value.toDouble(), min: 1, max: max.toDouble(), divisions: max - 1, onChanged: (v) => setState(() => value = v.round())),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(onPressed: value > 1 ? () => setState(() => value--) : null, icon: const Icon(Icons.remove)),
          IconButton(onPressed: value < max ? () => setState(() => value++) : null, icon: const Icon(Icons.add)),
        ]),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(bilingual(c, '取消', 'Cancel'))), FilledButton(onPressed: () => Navigator.pop(c, value), child: Text(bilingual(c, '設定', 'Set')))],
    )));
    if (result != null) (rest ? onBreak : onMinutes)(result);
  }

  Widget _journey(BuildContext context) {
    final available = unlocked.toList()..sort();
    final before = available.where((i) => i < scene);
    final after = available.where((i) => i > scene);
    final previous = before.isEmpty ? null : before.last;
    final next = after.isEmpty ? (scene + 1 < scenes.length ? scene + 1 : null) : after.first;
    Widget destination(int? index, bool back) {
      final label = back ? '前のエリア' : '次のエリア';
      final place = index == null ? '' : tr(context, scenes[index].location);
      return IconButton(
        tooltip: [tr(context, label), if (place.isNotEmpty) place].join(' · '),
        onPressed: index != null && unlocked.contains(index) && !running
            ? () => onChoose(index)
            : null,
        icon: Icon(back ? Icons.chevron_left : Icons.chevron_right),
      );
    }

    return Row(
      children: [
        destination(previous, true),
        Expanded(
          child: Column(
            children: [
              Text(
                '${tr(context, '現在地')} · ${scene + 1} / ${scenes.length} · ${tr(context, scenes[scene].location)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 5,
                children: [
                  for (var i = 0; i < scenes.length; i++)
                    Icon(
                      i == scene
                          ? Icons.radio_button_checked
                          : completed.contains(i)
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                      size: 12,
                      color: i == scene
                          ? AppTheme.accent
                          : completed.contains(i)
                              ? AppTheme.sunrise
                              : AppTheme.muted,
                    ),
                ],
              ),
            ],
          ),
        ),
        destination(next, false),
      ],
    );
  }

  Future<void> _handleTimer(BuildContext context) async {
    if (running || resting) {
      onTimer(null);
      return;
    }
    final details = await showDialog<FocusDetails>(
      context: context,
      builder: (_) => const FocusDetailsDialog(),
    );
    if (context.mounted && details != null) onTimer(details);
  }

  @override
  Widget build(BuildContext context) {
    final artwork = SceneMotionBackground(scene: scenes[scene], enabled: motion);
    if (immersive) {
      return ColoredBox(color: AppTheme.background, child: Stack(fit: StackFit.expand, children: [
        artwork,
        SafeArea(child: Align(alignment: Alignment.topRight, child: IconButton(
          tooltip: tr(context, '操作を表示'), onPressed: onImmersive,
          icon: const Icon(Icons.fullscreen_exit),
        ))),
      ]));
    }
    return ColoredBox(color: AppTheme.background, child: Stack(fit: StackFit.expand, children: [
      artwork,
      const IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xaa0b1728), Color(0x000b1728), Color(0x000b1728), Color(0xbf0b1728), AppTheme.background],
          stops: [0, .22, .43, .82, 1]),
      ))),
      SafeArea(child: LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Padding(padding: const EdgeInsets.fromLTRB(16, 8, 8, 0), child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr(context, scenes[scene].location), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.accent)),
                  Text(tr(context, scenes[scene].title), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                ])),
                IconButton(tooltip: tr(context, 'マップ'), onPressed: onMap, icon: const Icon(Icons.map_outlined)),
                IconButton(tooltip: tr(context, '没入モード'), onPressed: onImmersive, icon: const Icon(Icons.fullscreen)),
              ])),
              const SizedBox(height: 72),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: _journey(context)),
          Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), child: Card(
            color: AppTheme.background.withValues(alpha: 0.94),
            child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: Column(mainAxisSize: MainAxisSize.min, children: [
            DecoratedBox(decoration: BoxDecoration(
              color: AppTheme.selection,
              borderRadius: BorderRadius.circular(12),
            ), child: Row(children: [
              IconButton(
                tooltip: playing ? bilingual(context, '音声を一時停止', 'Pause audio') : bilingual(context, '音声を再生', 'Play audio'),
                onPressed: bgmStatus == BgmStatus.unavailable ? null : onPlay,
                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              ),
              Expanded(child: Text(tr(context, scenes[scene].sound), style: Theme.of(context).textTheme.bodyMedium)),
              IconButton(tooltip: tr(context, 'サウンド設定'), icon: const Icon(Icons.tune), onPressed: () => showModalBottomSheet<void>(
                context: context, builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: SingleChildScrollView(child: soundControls))),
              )),
            ])),
            const SizedBox(height: 10),
            if (bgmStatus == BgmStatus.error || bgmStatus == BgmStatus.unavailable)
              Text(tr(context, bgmStatus == BgmStatus.error ? 'BGM 再生エラー' : 'BGM 素材準備中'), style: Theme.of(context).textTheme.bodySmall),
            Text(resting ? bilingual(context, '休憩タイマー', 'Break timer') : tr(context, '集中タイマー')),
            Text(clock, style: Theme.of(context).textTheme.displayMedium?.copyWith(color: AppTheme.text, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
            if (!running && !resting) Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: [
              TextButton(onPressed: () => onPomodoro(!pomodoro), child: Text(bilingual(context, pomodoro ? 'ポモドーロ ON' : 'ポモドーロ OFF', pomodoro ? 'Pomodoro ON' : 'Pomodoro OFF'))),
              TextButton(onPressed: () => _durationDialog(context, false), child: Text(bilingual(context, '集中 $minutes分', 'Focus $minutes min'))),
              if (pomodoro) TextButton(onPressed: () => _durationDialog(context, true), child: Text(bilingual(context, '休憩 $breakMinutes分', 'Break $breakMinutes min'))),
            ]),
            Row(children: [
              if (running) ...[
                Expanded(child: OutlinedButton(onPressed: onPause, child: Text(paused ? bilingual(context, '再開', 'Resume') : bilingual(context, '一時停止', 'Pause')))),
                const SizedBox(width: 8),
              ],
              Expanded(child: FilledButton(onPressed: () => _handleTimer(context), child: Text(resting ? (running ? bilingual(context, '休憩を終了', 'End break') : bilingual(context, '休憩を始める', 'Start break')) : running ? tr(context, '集中を終了') : tr(context, '集中を始める')))),
            ]),
          ])))),
              ]),
            ]),
          ),
        );
      })),
    ]));
  }
}
