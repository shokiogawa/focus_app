import 'package:material_ui/material_ui.dart';
class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key, required this.hidden});
  final bool hidden;
  @override
  Widget build(BuildContext context) => hidden ? const SizedBox.shrink() : const Card(child: Padding(padding: EdgeInsets.all(16), child: Center(child: Text('広告スペース（仮）'))));
}
