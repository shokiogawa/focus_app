import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../summer_map/domain/scene.dart';
import '../application/diary_controller.dart';
import '../data/diary_notes_repository.dart';
import '../domain/diary_entry.dart';

const _paper = Color(0xfffff8e7);
const _ink = Color(0xff3d3a36);
const _rule = Color(0xffc9dbe2);
const _stampRed = Color(0xffd6493b);

class SummerDiaryPage extends ConsumerStatefulWidget {
  const SummerDiaryPage({super.key});

  @override
  ConsumerState<SummerDiaryPage> createState() => _SummerDiaryPageState();
}

class _SummerDiaryPageState extends ConsumerState<SummerDiaryPage> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int page) => _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );

  Future<void> _edit(DiaryEntry entry) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: entry.note),
    );
    if (!mounted || note == null) return;
    ref.read(diaryProvider.notifier).saveNote(entry.day, note);
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(diaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(bilingual(context, '夏休みの絵日記', 'Summer diary'))),
      body: SafeArea(
        child: entries.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    bilingual(context, 'まだ白紙です。\n集中すると、その日の1ページができます。',
                        'Nothing here yet.\nFocus once to create a page for the day.'),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : Column(children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: entries.length,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (_, index) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: _DiarySheet(
                            entry: entries[index],
                            onEdit: () => _edit(entries[index]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  IconButton(
                    tooltip: bilingual(context, '新しい日', 'Newer'),
                    onPressed: _page > 0 ? () => _turn(_page - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${_page + 1} / ${entries.length}'),
                  IconButton(
                    tooltip: bilingual(context, '前の日', 'Older'),
                    onPressed: _page < entries.length - 1 ? () => _turn(_page + 1) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ]),
              ]),
      ),
    );
  }
}

class _DiarySheet extends StatelessWidget {
  const _DiarySheet({required this.entry, required this.onEdit});
  final DiaryEntry entry;
  final VoidCallback onEdit;

  String _date(BuildContext context) {
    final day = entry.day;
    const week = ['月', '火', '水', '木', '金', '土', '日'];
    return bilingual(
      context,
      '${day.year}年${day.month}月${day.day}日（${week[day.weekday - 1]}）',
      MaterialLocalizations.of(context).formatMediumDate(day),
    );
  }

  String _text(BuildContext context) {
    final minutes = entry.seconds ~/ 60;
    final scene = entry.scene;
    final place = scene == null ? null : tr(context, scenes[scene].location);
    final titles = entry.titles.take(2);
    final ja = [
      'きょうは、${place == null ? '' : '$placeで\n'}${minutes < 1 ? 'すこしだけ' : '$minutes分'} しゅうちゅうした。',
      if (titles.isNotEmpty) '${titles.map((t) => '「$t」').join('と')}をがんばった。',
      if (entry.sessions > 1) 'ぜんぶで ${entry.sessions}回。',
    ].join('\n');
    final en = [
      'Today I focused for ${minutes < 1 ? 'a little while' : '$minutes min'}${place == null ? '' : ' ($place)'}.',
      if (titles.isNotEmpty) 'I worked on ${titles.join(' and ')}.',
      if (entry.sessions > 1) '${entry.sessions} sessions in total.',
    ].join('\n');
    return bilingual(context, ja, en);
  }

  @override
  Widget build(BuildContext context) {
    final scene = entry.scene;
    const body = TextStyle(color: _ink, fontSize: 17, height: 2);
    final line = MediaQuery.textScalerOf(context).scale(17) * 2;
    return DecoratedBox(
      decoration: BoxDecoration(color: _paper, borderRadius: BorderRadius.circular(6)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(_date(context), style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Stack(clipBehavior: Clip.none, children: [
            AspectRatio(
              aspectRatio: 1.05,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(border: Border.all(color: _ink, width: 2)),
                child: scene == null
                    ? const ColoredBox(
                        color: _rule,
                        child: Icon(Icons.wb_sunny_outlined, size: 72, color: _ink),
                      )
                    : Image.asset(
                        scenes[scene].imageAsset,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.5),
                        semanticLabel: tr(context, scenes[scene].title),
                      ),
              ),
            ),
            if (entry.stamp != DiaryStamp.none)
              Positioned(right: -4, bottom: -18, child: _Stamp(entry.stamp)),
          ]),
          const SizedBox(height: 18),
          CustomPaint(
            painter: _RulePainter(line),
            child: Text(
              [_text(context), if (entry.note.isNotEmpty) entry.note].join('\n'),
              style: body,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: const Color(0xff2b6f8a)),
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(entry.note.isEmpty
                  ? bilingual(context, 'ひとことを書く', 'Add a note')
                  : bilingual(context, 'ひとことを直す', 'Edit note')),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp(this.stamp);
  final DiaryStamp stamp;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -0.2,
        child: Container(
          width: 92,
          height: 92,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _paper.withValues(alpha: 0.88),
            border: Border.all(color: _stampRed, width: 3),
          ),
          child: FittedBox(
            child: Text(
              stamp == DiaryStamp.excellent
                  ? bilingual(context, 'たいへん\nよく\nできました', 'Excellent\nwork!')
                  : bilingual(context, 'よく\nできました', 'Well\ndone!'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: _stampRed, fontSize: 16, height: 1.25, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      );
}

class _RulePainter extends CustomPainter {
  const _RulePainter(this.line);
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _rule
      ..strokeWidth = 1;
    for (var y = line; y <= size.height + 1; y += line) {
      canvas.drawLine(Offset(0, y - 3), Offset(size.width, y - 3), paint);
    }
  }

  @override
  bool shouldRepaint(_RulePainter oldDelegate) => oldDelegate.line != line;
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});
  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(bilingual(context, 'きょうのひとこと', 'Note of the day')),
        content: TextField(
          controller: _text,
          autofocus: true,
          maxLength: DiaryNotesRepository.maxLength,
          decoration: InputDecoration(
            hintText: bilingual(context, '例：苦手な問題が解けた', 'e.g. Solved a hard problem'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(bilingual(context, 'キャンセル', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_text.text),
            child: Text(bilingual(context, '保存', 'Save')),
          ),
        ],
      );
}

/// Entry point shown at the top of the records screen.
class SummerDiaryCard extends StatelessWidget {
  const SummerDiaryCard({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.auto_stories_outlined, color: AppTheme.sunrise),
          title: Text(bilingual(context, '夏休みの絵日記', 'Summer diary')),
          subtitle: Text(bilingual(context, '集中した日が、1ページになります', 'Each day you focus becomes a page')),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
