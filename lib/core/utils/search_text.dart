/// Text matching for on-screen search: case, Arabic letter forms
/// (أ إ آ ا, ة ه, ى ي), diacritics and Arabic-Indic digits are ignored, so
/// "احمد" finds "أحمد" and "٠١٠" finds "010".
abstract final class SearchText {
  static final RegExp _marks = RegExp('[\u064B-\u0652\u0640]');

  static String fold(String text) {
    final StringBuffer out = StringBuffer();
    for (final int code in text.toLowerCase().replaceAll(_marks, '').runes) {
      out.write(switch (code) {
        0x0623 || 0x0625 || 0x0622 => 'ا',
        0x0629 => 'ه',
        0x0649 => 'ي',
        >= 0x0660 && <= 0x0669 => String.fromCharCode(code - 0x0660 + 0x30),
        >= 0x06F0 && <= 0x06F9 => String.fromCharCode(code - 0x06F0 + 0x30),
        _ => String.fromCharCode(code),
      });
    }
    return out.toString().trim();
  }

  /// True when every word of [query] appears in one of [fields].
  static bool matches(String query, Iterable<String> fields) {
    final List<String> words = fold(query)
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return true;
    final String haystack = fold(fields.join(' '));
    return words.every(haystack.contains);
  }
}
