import 'package:material_ui/material_ui.dart';

import '../../../core/localization/strings.dart';
import '../../focus_records/data/focus_records_repository.dart';
import '../../focus_records/domain/focus_tag.dart';
import '../../focus_records/presentation/focus_tag_chips.dart';

class FocusDetailsDialog extends StatefulWidget {
  const FocusDetailsDialog({super.key, required this.minutes, required this.completed});

  final int minutes;
  final bool completed;

  @override
  State<FocusDetailsDialog> createState() => _FocusDetailsDialogState();
}

class _FocusDetailsDialogState extends State<FocusDetailsDialog> {
  String _title = '';
  final _tags = <String>{};

  void _save() {
    Navigator.of(context).pop<FocusDetails>(
      (title: _title.trim(), tags: List.unmodifiable(_tags)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.completed
          ? bilingual(context, '集中完了！', 'Focus complete!')
          : bilingual(context, 'おつかれさまでした', 'Good work')),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.minutes < 1
              ? bilingual(context, '絵日記に残しました。', 'Saved to your diary.')
              : bilingual(context, '${widget.minutes}分の集中を、絵日記に残しました。', '${widget.minutes} min saved to your diary.')),
          const SizedBox(height: 16),
          Text(bilingual(context, '何をしましたか？（任意）', 'What did you work on? (optional)')),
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
          child: Text(bilingual(context, 'スキップ', 'Skip')),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(bilingual(context, '保存', 'Save')),
        ),
      ],
    );
  }
}
