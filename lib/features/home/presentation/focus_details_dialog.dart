import 'package:material_ui/material_ui.dart';

import '../../../core/localization/strings.dart';
import '../../focus_records/data/focus_records_repository.dart';

class FocusDetailsDialog extends StatefulWidget {
  const FocusDetailsDialog({super.key});

  @override
  State<FocusDetailsDialog> createState() => _FocusDetailsDialogState();
}

class _FocusDetailsDialogState extends State<FocusDetailsDialog> {
  String _title = '';
  String _tags = '';

  void _start() {
    final tags = _tags
        .split(RegExp(r'[,、，]'))
        .map((tag) => tag.trim().replaceFirst(RegExp(r'^#+'), '').trim())
        .where((tag) => tag.isNotEmpty)
        .toSet();
    Navigator.of(context).pop<FocusDetails>(
      (title: _title.trim(), tags: List.unmodifiable(tags)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(bilingual(context, '今回の集中内容', 'Focus session details')),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            maxLength: 100,
            onChanged: (value) => _title = value,
            decoration: InputDecoration(
              labelText: bilingual(context, 'タイトル（任意）', 'Title (optional)'),
            ),
          ),
          TextField(
            maxLength: 120,
            onChanged: (value) => _tags = value,
            onSubmitted: (_) => _start(),
            decoration: InputDecoration(
              labelText: bilingual(context, 'タグ（任意）', 'Tags (optional)'),
              helperText: bilingual(context, '複数のタグは読点かカンマで区切る', 'Separate tags with commas'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(bilingual(context, 'キャンセル', 'Cancel')),
        ),
        FilledButton(
          onPressed: _start,
          child: Text(bilingual(context, '集中を開始', 'Start focusing')),
        ),
      ],
    );
  }
}
