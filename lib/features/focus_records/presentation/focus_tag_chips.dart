import 'package:material_ui/material_ui.dart';

import '../../../core/localization/strings.dart';
import '../domain/focus_tag.dart';

String focusTagLabel(BuildContext context, String value) {
  final tag = FocusTag.fromStored(value);
  return tag == null ? value : bilingual(context, tag.japanese, tag.english);
}

IconData focusTagIcon(String value) => switch (FocusTag.fromStored(value)) {
  FocusTag.study => Icons.school_outlined,
  FocusTag.work => Icons.work_outline,
  FocusTag.reading => Icons.menu_book,
  FocusTag.coding => Icons.code,
  FocusTag.writing => Icons.edit_outlined,
  FocusTag.creative => Icons.palette_outlined,
  FocusTag.planning => Icons.event_note,
  FocusTag.other || null => Icons.label_outline,
};

class FocusTagChips extends StatelessWidget {
  const FocusTagChips({
    super.key,
    required this.tags,
    required this.selected,
    required this.onToggle,
  });

  final Iterable<String> tags;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final tag in tags)
        FilterChip(
          avatar: Icon(focusTagIcon(tag), size: 18),
          label: Text(focusTagLabel(context, tag)),
          selected: selected.contains(tag),
          onSelected: (_) => onToggle(tag),
        ),
    ],
  );
}
