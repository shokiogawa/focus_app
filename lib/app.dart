import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'app_shell.dart';

class SummerApp extends StatelessWidget {
  const SummerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'あの夏のつづき',
    theme: AppTheme.dark,
    home: const SummerHome(),
  );
}
