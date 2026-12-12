import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';

/// A parent's phone and who they are to the student.
class GuardianInput {
  const GuardianInput({required this.phone, required this.relation});

  final String phone;
  final GuardianRelation relation;
}

/// The student's form as `POST /api/Student` and `PUT /api/Student/{id}` take it (form-data,
/// `nizom-docs/api/students.md` §5). A blank email or address is left out (the server keeps "not
/// set"); the birthday is always sent when known, because an edit without it wipes it.
class StudentForm {
  const StudentForm({
    required this.fullName,
    required this.phone,
    required this.gender,
    this.birthday,
    this.email = '',
    this.address = '',
    this.guardians = const [],
    this.activeStatus,
  });

  final String fullName;
  final String phone;
  final Gender gender;
  final DateTime? birthday;
  final String email;
  final String address;
  final List<GuardianInput> guardians;

  /// Only on an edit: active, inactive or finished (set by hand only).
  final GroupStatus? activeStatus;

  /// The form fields. On an edit an empty guardian list is sent as `clearGuardians`: multipart
  /// cannot tell "none" from "not sent".
  List<MapEntry<String, String>> toFields({required bool edit}) => [
    MapEntry('FullName', fullName.trim()),
    MapEntry('PhoneNumber', normalizePhone(phone)),
    MapEntry('Gender', '${gender.value}'),
    if (birthday case final day?) MapEntry('Birthday', formatApiDate(day)),
    if (email.trim().isNotEmpty) MapEntry('Email', email.trim()),
    if (address.trim().isNotEmpty) MapEntry('Address', address.trim()),
    for (final (i, guardian) in guardians.indexed) ...[
      MapEntry('Guardians[$i].PhoneNumber', normalizePhone(guardian.phone)),
      MapEntry('Guardians[$i].Relation', '${guardian.relation.apiValue}'),
    ],
    if (edit && guardians.isEmpty) const MapEntry('ClearGuardians', 'true'),
    if (edit && activeStatus != null)
      MapEntry('ActiveStatus', '${activeStatus!.value}'),
  ];
}

/// What the form checks before sending, as the web does.
abstract final class StudentFormRules {
  static const nameMin = 2;
  static const nameMax = 100;
  static const addressMax = 200;
  static const maxGuardians = 4;

  static final RegExp _phone = RegExp(r'^\+?\d{9,13}$');
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool validName(String raw) {
    final name = raw.trim();
    return name.length >= nameMin && name.length <= nameMax;
  }

  /// 9 to 13 digits, a leading `+` allowed; spaces, dashes and brackets are dropped first.
  static bool validPhone(String raw) => _phone.hasMatch(normalizePhone(raw));

  static bool validOptionalEmail(String raw) =>
      raw.trim().isEmpty || _email.hasMatch(raw.trim());
}
