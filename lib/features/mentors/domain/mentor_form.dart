import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';

/// A teacher's form as `POST /api/Mentor` and `PUT /api/Mentor` take it (form-data,
/// `nizom-docs/api/mentors.md`). An edit replaces everything, so the form carries all the card
/// shows; a blank email or address is left out.
class MentorForm {
  const MentorForm({
    required this.fullName,
    required this.phone,
    required this.gender,
    this.birthday,
    this.email = '',
    this.address = '',
    this.experience,
    this.activeStatus,
  });

  final String fullName;
  final String phone;
  final Gender gender;
  final DateTime? birthday;
  final String email;
  final String address;

  /// Years of work.
  final int? experience;

  /// Only on an edit: works here, paused or finished.
  final GroupStatus? activeStatus;

  /// The form fields; [centerId] names the branch (a SuperAdmin on create, everyone on an edit).
  List<MapEntry<String, String>> toFields({
    required bool edit,
    required int? centerId,
  }) => [
    MapEntry('FullName', fullName.trim()),
    MapEntry('PhoneNumber', normalizePhone(phone)),
    MapEntry('Gender', '${gender.value}'),
    if (birthday case final day?) MapEntry('Birthday', formatApiDate(day)),
    if (email.trim().isNotEmpty) MapEntry('Email', email.trim()),
    if (address.trim().isNotEmpty) MapEntry('Address', address.trim()),
    if (experience case final years?) MapEntry('Experience', '$years'),
    if (centerId != null) MapEntry('CenterId', '$centerId'),
    if (edit && activeStatus != null)
      MapEntry('ActiveStatus', '${activeStatus!.value}'),
  ];
}

/// What the form checks before sending.
abstract final class MentorFormRules {
  static const nameMin = 2;
  static const nameMax = 100;
  static const addressMax = 200;
  static const experienceMax = 80;

  // A teacher's name, phone and email follow the same rules as a student's.
  static bool validName(String raw) => StudentFormRules.validName(raw);
  static bool validPhone(String raw) => StudentFormRules.validPhone(raw);
  static bool validOptionalEmail(String raw) =>
      StudentFormRules.validOptionalEmail(raw);

  /// Empty is allowed (the field is optional); otherwise whole years 0..[experienceMax].
  static bool validExperience(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return true;
    final years = int.tryParse(text);
    return years != null && years >= 0 && years <= experienceMax;
  }

  static int? parseExperience(String raw) => int.tryParse(raw.trim());
}
