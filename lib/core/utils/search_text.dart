/// Where people and groups are looked for on the server: one letter finds half of the branch, so
/// the lists wait for the second one, as on the web.
const int minSearchLength = 2;

/// What a list of people is asked for: a phone typed or pasted with "+", spaces, dashes or brackets
/// goes as bare digits, the way the server keeps it; any other text goes as it is.
String personSearchText(String text) {
  final value = text.trim();
  if (!_phoneLike.hasMatch(value)) return value;
  final digits = value.replaceAll(RegExp(r'\D'), '');
  return digits.isEmpty ? value : digits;
}

final RegExp _phoneLike = RegExp(r'^\+?[\d\s()-]+$');

/// Whether [name] has what the person typed as [query] in it, for the lists the phone already has
/// (screens, options, the month's people): in any case, with "е" for "ё" and the Tajik letters as
/// the ones a keyboard without them has ("гурух" finds "гурӯҳ"). An empty query fits every name.
bool matchesSearch(String name, String query) =>
    _plain(name).contains(_plain(query.trim()));

String _plain(String text) {
  final buffer = StringBuffer();
  for (final letter in text.toLowerCase().split('')) {
    buffer.write(_plainLetters[letter] ?? letter);
  }
  return buffer.toString();
}

const _plainLetters = {
  '\u0451': '\u0435', // ё
  '\u04e3': '\u0438', // ӣ
  '\u04ef': '\u0443', // ӯ
  '\u049b': '\u043a', // қ
  '\u0493': '\u0433', // ғ
  '\u04b3': '\u0445', // ҳ
  '\u04b7': '\u0447', // ҷ
};
