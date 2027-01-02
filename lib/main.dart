import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers/preferences_provider.dart';
import 'app.dart';
import 'features/audio/data/background_audio.dart';
import 'features/focus_timer/application/focus_timer_controller.dart';
import 'features/focus_timer/data/local_timer_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeBackgroundAudio();
  final prefs = await SharedPreferences.getInstance();
  final notifications = LocalTimerNotifications(prefs);
  await notifications.initialize();
  runApp(ProviderScope(overrides: [
    preferencesProvider.overrideWithValue(prefs),
    timerNotificationsProvider.overrideWithValue(notifications),
  ], child: const SummerApp()));
}
