import '../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key, required this.hidden});
  final bool hidden;
  @override
  Widget build(BuildContext context) => hidden ? const SizedBox.shrink() : Card(child: Padding(padding: const EdgeInsets.all(16), child: Center(child: Text(tr(context, '広告スペース（仮）')))));
}
