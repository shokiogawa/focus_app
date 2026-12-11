enum FocusTag {
  study('勉強', 'Study'),
  work('仕事', 'Work'),
  reading('読書', 'Reading'),
  coding('プログラミング', 'Coding'),
  writing('執筆', 'Writing'),
  creative('創作', 'Creative'),
  planning('計画', 'Planning'),
  other('その他', 'Other');

  const FocusTag(this.japanese, this.english);

  final String japanese, english;

  String get id => 'focus:$name';

  static FocusTag? fromStored(String value) {
    final key = value.trim().replaceFirst(RegExp(r'^#+'), '').toLowerCase();
    for (final tag in values) {
      if (key == tag.id || key == tag.japanese || key == tag.english.toLowerCase()) {
        return tag;
      }
    }
    return null;
  }

  static String normalize(String value) => fromStored(value)?.id ?? value.trim().replaceFirst(RegExp(r'^#+'), '').trim();
}
