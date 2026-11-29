import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData get dark => ThemeData.dark(useMaterial3: true).copyWith(
    scaffoldBackgroundColor: const Color(0xff141917),
    colorScheme: const ColorScheme.dark(primary: Color(0xffa7bfa9), surface: Color(0xff1c2420)),
  );
}
