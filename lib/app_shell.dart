import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/home/presentation/home_page.dart';
import 'features/summer_map/domain/scene.dart';
import 'features/summer_map/application/scene_controller.dart';
import 'features/summer_map/presentation/summer_map_page.dart';
import 'features/focus_timer/application/focus_timer_controller.dart';
import 'features/focus_records/data/focus_records_repository.dart';
import 'features/focus_records/application/focus_records_controller.dart';
import 'features/focus_records/presentation/focus_records_page.dart';
import 'features/purchase/data/demo_purchase_repository.dart';
import 'features/purchase/presentation/purchase_dialog.dart';
import 'features/settings/application/sound_settings_controller.dart';
import 'features/settings/presentation/sound_controls.dart';
import 'features/settings/presentation/settings_page.dart';

class SummerHome extends StatefulWidget {
  const SummerHome({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<SummerHome> createState() => _SummerHomeState();
}
class _SummerHomeState extends State<SummerHome> {
  int page = 0, filter = 0;
  late final FocusRecordsController records;
  late final FocusTimerController timer;
  late final DemoPurchaseRepository purchases;
  late final SoundSettingsController sound;
  late final SceneController scene;
  @override
  void initState() {
    super.initState();
    records = FocusRecordsController(FocusRecordsRepository(widget.prefs))..addListener(refresh);
    timer = FocusTimerController(records.add)..addListener(refresh);
    purchases = DemoPurchaseRepository(widget.prefs);
    sound = SoundSettingsController(widget.prefs)..addListener(refresh);
    scene = SceneController(totalSeconds: () => records.totalSeconds, owned: () => purchases.owned)..addListener(refresh);
  }
  void refresh() { if (mounted) setState(() {}); }
  @override
  void dispose() {
    timer.dispose(); records.dispose(); sound.dispose(); scene.dispose();
    super.dispose();
  }
  void choose(int i) {
    if (!scene.unlocked(i)) return;
    scene.choose(i);
    setState(() => page = 0);
  }
  Future<void> purchase(int i) async {
    final option = await showPurchaseDialog(context, scenes[i].title);
    if (!mounted || option == null) return;
    await purchases.purchase(i, option);
    if (mounted) choose(i);
  }
  Widget soundControls() => SoundControls(
    bgm: sound.bgm, ambient: sound.ambient, motion: sound.motion,
    onBgm: sound.setBgm, onAmbient: sound.setAmbient, onMotion: sound.setMotion,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: scene.immersive ? null : AppBar(title: const Text('あの夏のつづき'), actions: [IconButton(onPressed: () => setState(() => page = 3), icon: const Icon(Icons.settings_outlined))]),
    body: SafeArea(child: [
      HomePage(scene: scene.selected, immersive: scene.immersive, playing: scene.playing, onImmersive: scene.toggleImmersive, onPlay: scene.togglePlay, step: scene.step, minutes: timer.minutes, remaining: timer.remaining, running: timer.running, onMinutes: timer.select, onTimer: timer.toggle, soundControls: soundControls()),
      SummerMapPage(filter: filter, onFilter: (v) => setState(() => filter = v), unlocked: scene.unlocked, choose: choose, purchase: purchase, complete: purchases.complete),
      FocusRecordsPage(period: records.period, onPeriod: records.selectPeriod, totalLabel: records.totalLabel, periodLabel: records.periodLabel, count: records.count, history: records.history, complete: purchases.complete),
      SettingsPage(soundControls: soundControls(), ownedCount: purchases.owned.length, complete: purchases.complete),
    ][page]),
    bottomNavigationBar: scene.immersive ? null : NavigationBar(selectedIndex: page, onDestinationSelected: (i) => setState(() => page = i), destinations: const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'ホーム'),
      NavigationDestination(icon: Icon(Icons.map_outlined), label: '夏めぐり'),
      NavigationDestination(icon: Icon(Icons.bar_chart), label: '記録'),
      NavigationDestination(icon: Icon(Icons.settings_outlined), label: '設定'),
    ]),
  );
}
