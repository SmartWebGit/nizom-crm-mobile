/// What the search box above the applications asks the server for: a phone (`phoneNumber`) when
/// the text is made of digits (a «+» at the start, spaces, dashes and brackets are allowed), a name
/// (`fullName`) otherwise. The server filters each by a part of the value, so a few digits find
/// the number.
class CandidateSearch {
  const CandidateSearch._({this.fullName, this.phoneNumber});

  /// `null` for an empty text, which asks for everything.
  factory CandidateSearch.parse(String text) {
    final value = text.trim();
    if (value.isEmpty) return const CandidateSearch._();
    if (_phoneLike.hasMatch(value)) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= _minDigits) {
        return CandidateSearch._(
          phoneNumber: value.startsWith('+') ? '+$digits' : digits,
        );
      }
    }
    return CandidateSearch._(fullName: value);
  }

  /// Fewer digits are not a phone: «5» may be the start of a name in any language.
  static const int _minDigits = 3;

  static final RegExp _phoneLike = RegExp(r'^\+?[\d\s()-]+$');

  final String? fullName;
  final String? phoneNumber;
}
