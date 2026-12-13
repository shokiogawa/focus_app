import 'package:flutter/services.dart';
import 'core/localization/strings.dart';
import 'core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/home/presentation/home_page.dart';
import 'features/audio/application/bgm_controller.dart';
import 'features/summer_map/domain/scene.dart';
import 'features/summer_map/application/scene_controller.dart';
import 'features/summer_map/presentation/summer_map_page.dart';
import 'features/focus_timer/application/focus_timer_controller.dart';
import 'features/focus_records/application/focus_records_controller.dart';
import 'features/focus_records/presentation/focus_records_page.dart';
import 'features/purchase/application/purchase_controller.dart';
import 'features/purchase/presentation/purchase_dialog.dart';
import 'features/settings/application/sound_settings_controller.dart';
import 'features/settings/presentation/sound_controls.dart';
import 'features/settings/presentation/settings_page.dart';

class NavigationController extends Notifier<int> {
  @override
  int build() => 0;
  void select(int value) => state = value;
}
final navigationProvider = NotifierProvider<NavigationController, int>(NavigationController.new);

class SceneFilterController extends Notifier<int> {
  @override
  int build() => 0;
  void select(int value) => state = value;
}
final sceneFilterProvider = NotifierProvider<SceneFilterController, int>(SceneFilterController.new);

class SummerHome extends ConsumerWidget {
  const SummerHome({super.key});
  void choose(WidgetRef ref, int i) {
    if (!ref.read(unlockedScenesProvider).contains(i)) return;
    if (ref.read(focusTimerProvider).running && ref.read(sceneProvider).selected != i) return;
    ref.read(sceneProvider.notifier).choose(i);
    ref.read(navigationProvider.notifier).select(0);
  }
  Future<void> purchase(BuildContext context, WidgetRef ref, int i) async {
    final option = await showPurchaseDialog(context, tr(context, scenes[i].title));
    if (!context.mounted || option == null) return;
    await ref.read(purchaseProvider.notifier).purchase(i, option);
    if (context.mounted) choose(ref, i);
  }
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep the player active while switching between tabs.
    ref.watch(bgmProvider.select((_) => true));
    final page = ref.watch(navigationProvider);
    final immersive = ref.watch(sceneProvider.select((s) => s.immersive));
    final home = page == 0;
    ref.listen(focusTimerProvider.select((s) => s.completion), (previous, next) {
      if (previous == null || next == previous) return;
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.mediumImpact();
      final resting = ref.read(focusTimerProvider).resting;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resting ? bilingual(context, '集中完了！休憩しましょう', 'Focus complete! Take a break.') : bilingual(context, 'タイマー完了！', 'Timer complete!'))));
    });
    ref.listen(completedScenesProvider, (previous, next) {
      if (previous == null) return;
      final newlyCompleted = next.difference(previous);
      if (newlyCompleted.isEmpty) return;
      final title = tr(context, scenes[newlyCompleted.first].title);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(bilingual(context, '思い出を達成しました！ $title', 'Memory completed! $title'))));
    });
    return Scaffold(
      extendBody: home && !immersive,
      appBar: home || immersive ? null : AppBar(title: Text('natumori'), actions: [IconButton(onPressed: () => ref.read(navigationProvider.notifier).select(3), icon: const Icon(Icons.settings_outlined))]),
      body: Consumer(builder: (context, ref, _) {
        switch (page) {
          case 0:
            final scene = ref.watch(sceneProvider);
            final timer = ref.watch(focusTimerProvider);
            final bgm = ref.watch(bgmProvider);
            final sc = ref.read(sceneProvider.notifier);
            final tc = ref.read(focusTimerProvider.notifier);
            return HomePage(motion: ref.watch(soundSettingsProvider.select((s) => s.motion)), bgmStatus: bgm, scene: scene.selected, immersive: scene.immersive, playing: scene.playing, onImmersive: sc.toggleImmersive, onPlay: sc.togglePlay, minutes: timer.minutes, remaining: timer.remaining, running: timer.running, paused: timer.paused, pomodoro: timer.pomodoro, resting: timer.resting, breakMinutes: timer.breakMinutes, onPause: tc.pauseOrResume, onPomodoro: tc.setPomodoro, onBreak: tc.selectBreak, onMinutes: tc.select, onTimer: (details) => tc.toggle(scene: scene.selected, details: details), soundControls: const _SoundControls(), unlocked: ref.watch(unlockedScenesProvider), completed: ref.watch(completedScenesProvider), onMap: () => ref.read(navigationProvider.notifier).select(1), onChoose: (i) => choose(ref, i));
          case 1:
            final unlocked = ref.watch(unlockedScenesProvider);
            return SafeArea(child: SummerMapPage(sceneSeconds: ref.watch(focusRecordsProvider.select((s) => s.sceneSeconds)), completedScenes: ref.watch(completedScenesProvider), filter: ref.watch(sceneFilterProvider), onFilter: ref.read(sceneFilterProvider.notifier).select, unlocked: unlocked.contains, choose: (i) {
              if (ref.read(focusTimerProvider).running && ref.read(sceneProvider).selected != i) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, '集中を終了してから場所を変更してください'))));
                return;
              }
              choose(ref, i);
            }, purchase: (i) => purchase(context, ref, i), complete: ref.watch(purchaseProvider.select((s) => s.complete))));
          case 2:
            final records = ref.watch(focusRecordsProvider);
            return SafeArea(child: FocusRecordsPage(period: records.period, onPeriod: ref.read(focusRecordsProvider.notifier).selectPeriod, totalLabel: records.totalLabel, periodLabel: records.periodLabel, count: records.count, history: records.history, breakdown: records.breakdown, dailyTotals: records.dailyTotals, dates: records.dates, titleQuery: records.titleQuery, tagQuery: records.tagQuery, tagOptions: records.tagOptions, onFilter: ref.read(focusRecordsProvider.notifier).filterAnalysis, complete: ref.watch(purchaseProvider.select((s) => s.complete))));
          default:
            final purchases = ref.watch(purchaseProvider);
            return SafeArea(child: SettingsPage(soundControls: const _SoundControls(), ownedCount: purchases.owned.length, complete: purchases.complete));
        }
      }),
      bottomNavigationBar: immersive ? null : NavigationBar(backgroundColor: home ? AppTheme.background.withValues(alpha: 0.91) : null, selectedIndex: page, onDestinationSelected: ref.read(navigationProvider.notifier).select, destinations: [
        NavigationDestination(icon: const Icon(Icons.home_outlined), label: tr(context, 'ホーム')),
        NavigationDestination(icon: const Icon(Icons.map_outlined), label: tr(context, '夏めぐり')),
        NavigationDestination(icon: const Icon(Icons.bar_chart), label: tr(context, '記録')),
        NavigationDestination(icon: const Icon(Icons.settings_outlined), label: tr(context, '設定')),
      ]),
    );
  }
}
class _SoundControls extends ConsumerWidget {
  const _SoundControls();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sound = ref.watch(soundSettingsProvider);
    final controller = ref.read(soundSettingsProvider.notifier);
    return SoundControls(bgm: sound.bgm, ambient: sound.ambient, motion: sound.motion, onBgm: controller.setBgm, onAmbient: controller.setAmbient, onMotion: controller.setMotion);
  }
}
