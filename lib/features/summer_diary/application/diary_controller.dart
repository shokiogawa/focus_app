import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/preferences_provider.dart';
import '../../focus_records/application/focus_records_controller.dart';
import '../../summer_map/domain/scene.dart';
import '../data/diary_notes_repository.dart';
import '../domain/diary_entry.dart';

final diaryNotesRepositoryProvider = Provider<DiaryNotesRepository>(
  (ref) => DiaryNotesRepository(ref.watch(preferencesProvider)),
);
final diaryProvider = NotifierProvider<DiaryController, List<DiaryEntry>>(DiaryController.new);

class DiaryController extends Notifier<List<DiaryEntry>> {
  @override
  List<DiaryEntry> build() {
    // Saved sessions are append-only, so the count is enough to detect changes.
    ref.watch(focusRecordsProvider.select((s) => s.count));
    return _entries();
  }

  List<DiaryEntry> _entries() {
    final sessions = ref.read(focusRecordsRepositoryProvider).sessions;
    return buildDiary(
      sessions.map((s) {
        final scene = s.scene;
        return (
          started: s.started,
          seconds: s.seconds,
          scene: scene != null && scene >= 0 && scene < scenes.length ? scene : null,
          title: s.details?.title ?? '',
        );
      }),
      ref.read(diaryNotesRepositoryProvider).notes,
    );
  }

  void saveNote(DateTime day, String text) {
    ref.read(diaryNotesRepositoryProvider).save(diaryDayKey(day), text);
    state = _entries();
  }
}
