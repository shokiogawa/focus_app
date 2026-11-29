import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'app_shell.dart';

class SummerApp extends StatelessWidget {
  const SummerApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'あの夏のつづき',
    theme: AppTheme.dark,
    home: SummerHome(prefs: prefs),
  );
}
