import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores the optional one-line note of each diary page on the device.
class DiaryNotesRepository {
  DiaryNotesRepository(this.prefs) : _notes = _read(prefs.getString(key));

  static const key = 'diary_notes_v1';
  static const maxLength = 60;

  final SharedPreferences prefs;
  final Map<String, String> _notes;

  Map<String, String> get notes => Map.unmodifiable(_notes);

  void save(String dayKey, String text) {
    final note = String.fromCharCodes(text.trim().runes.take(maxLength)).trim();
    if (note.isEmpty) {
      _notes.remove(dayKey);
    } else {
      _notes[dayKey] = note;
    }
    unawaited(prefs.setString(key, jsonEncode(_notes)));
  }

  static Map<String, String> _read(String? raw) {
    if (raw == null) return {};
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return {};
      return {
        for (final entry in data.entries)
          if (entry.value case final String note) entry.key: note,
      };
    } on FormatException {
      return {};
    }
  }
}
