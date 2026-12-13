"""Set up deterministic sample data for the simulator-only screenshot build."""
from pathlib import Path

def update(filename, target, replacement):
    path = Path(filename)
    source = path.read_text()
    assert source.count(target) == 1, filename
    path.write_text(source.replace(target, replacement, 1))

update('lib/main.dart', '  runApp(', """  await prefs.setBool('onboarding_v1_done', true);
  await prefs.setBool('demoComplete', true);
  final today = DateTime(2026, 12, 13);
  String sample(int hour, int minutes, String title, List<String> tags) {
    final date = DateTime(today.year, today.month, today.day - hour % 7, hour);
    final payload = Uri.encodeComponent(jsonEncode({'title': title, 'tags': tags}));
    return '${date.toIso8601String()}|${minutes * 60}|0|$payload';
  }
  await prefs.setStringList('records', [
    sample(9, 45, '英語のリスニング', ['focus:study']),
    sample(10, 60, '数学の復習', ['focus:study']),
    sample(13, 30, '読書', ['focus:reading']),
    sample(15, 25, '企画書の下書き', ['focus:work', 'focus:writing']),
  ]);
  runApp(""")
p = Path('lib/main.dart')
p.write_text("import 'dart:convert';\n" + p.read_text())
update('lib/features/focus_records/application/focus_records_controller.dart', '    final now = DateTime.now();', '    final now = DateTime(2026, 12, 13);')
update('lib/app.dart', '    title: ', "    locale: const Locale('ja'),\n    title: ")
update('lib/app_shell.dart', 'class NavigationController extends Notifier<int> {\n  @override\n  int build() => 0;', """class NavigationController extends Notifier<int> {
  @override
  int build() {
    final marker = File('${Directory.systemTemp.path}/natsumori_preview_page');
    return marker.existsSync() ? int.tryParse(marker.readAsStringSync()) ?? 0 : 0;
  }""")
p = Path('lib/app_shell.dart')
p.write_text("import 'dart:io';\n" + p.read_text())

# Select an unlocked spot only in the capture build to show the detail state.
update('lib/features/summer_map/presentation/summer_map_page.dart', '  int? _selected;', '  int? _selected = 1;')
