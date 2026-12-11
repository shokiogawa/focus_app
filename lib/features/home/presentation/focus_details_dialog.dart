import 'package:material_ui/material_ui.dart';

import '../../../core/localization/strings.dart';
import '../../focus_records/data/focus_records_repository.dart';
import '../../focus_records/domain/focus_tag.dart';
import '../../focus_records/presentation/focus_tag_chips.dart';

class FocusDetailsDialog extends StatefulWidget {
  const FocusDetailsDialog({super.key});

  @override
  State<FocusDetailsDialog> createState() => _FocusDetailsDialogState();
}

class _FocusDetailsDialogState extends State<FocusDetailsDialog> {
  String _title = '';
  final _tags = <String>{};

  void _start() {
    Navigator.of(context).pop<FocusDetails>(
      (title: _title.trim(), tags: List.unmodifiable(_tags)),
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
          Text(bilingual(context, 'タグ（任意）', 'Tags (optional)')),
          FocusTagChips(
            tags: FocusTag.values.map((tag) => tag.id),
            selected: _tags,
            onToggle: (tag) => setState(() {
              if (!_tags.remove(tag)) _tags.add(tag);
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            maxLength: 100,
            onChanged: (value) => _title = value,
            decoration: InputDecoration(
              labelText: bilingual(context, 'タイトル（任意）', 'Title (optional)'),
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
