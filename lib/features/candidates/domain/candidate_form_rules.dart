import 'package:nizom_crm_mobile/core/utils/phone.dart';

/// The checks the server makes on a new application (`nizom-docs/api/leads-candidates.md`,
/// `POST /api/candidates/public`), so the form says what is wrong before sending.
abstract final class CandidateFormRules {
  static const int nameMin = 2;
  static const int nameMax = 100;
  static const int ageMin = 6;
  static const int ageMax = 100;
  static const int lessonTimeMax = 50;
  static const int howFoundMax = 100;
  static const int notesMax = 500;

  static final RegExp _phone = RegExp(r'^\+?\d{9,13}$');

  static bool validName(String raw) {
    final name = raw.trim();
    return name.length >= nameMin && name.length <= nameMax;
  }

  /// 9 to 13 digits, a leading `+` allowed; spaces, dashes and brackets are dropped first.
  static bool validPhone(String raw) => _phone.hasMatch(normalizePhone(raw));

  /// An empty parent's phone is fine: it is not required.
  static bool validOptionalPhone(String raw) =>
      raw.trim().isEmpty || validPhone(raw);

  static int? age(String raw) {
    final age = int.tryParse(raw.trim()); // design-ok: a typed number
    return age != null && age >= ageMin && age <= ageMax ? age : null;
  }
}
