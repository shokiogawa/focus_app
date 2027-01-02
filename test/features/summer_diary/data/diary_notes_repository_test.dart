import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/summer_diary/data/diary_notes_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> prefs([Map<String, Object> values = const {}]) {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  test('notes are trimmed, limited, persisted and removable', () async {
    final store = await prefs();
    final repository = DiaryNotesRepository(store);
    repository.save('2026-08-01', '  hello  ');
    repository.save('2026-08-02', 'あ' * 70);
    await Future<void>.delayed(Duration.zero);
    final restored = DiaryNotesRepository(store);
    expect(restored.notes['2026-08-01'], 'hello');
    expect(restored.notes['2026-08-02'], 'あ' * 60);
    restored.save('2026-08-01', '   ');
    expect(restored.notes.containsKey('2026-08-01'), isFalse);
  });

  test('broken data is ignored', () async {
    for (final raw in ['{', '[]', '{"2026-08-01": 1}']) {
      final store = await prefs({DiaryNotesRepository.key: raw});
      expect(DiaryNotesRepository(store).notes, isEmpty);
    }
  });
}
