import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';

/// An employee's form as `POST /api/Employees` and `PUT /api/Employees` take it (form-data,
/// `nizom-docs/api/users-employees.md`). The address is required here, unlike a teacher's.
class EmployeeForm {
  const EmployeeForm({
    required this.fullName,
    required this.phone,
    required this.address,
    required this.role,
    required this.gender,
    this.birthday,
    this.email = '',
    this.experience,
    this.activeStatus,
  });

  final String fullName;
  final String phone;
  final String address;
  final Role role;
  final Gender gender;
  final DateTime? birthday;
  final String email;
  final int? experience;

  /// Only on an edit.
  final GroupStatus? activeStatus;

  /// The form fields. An edit names the employee in [id]; a SuperAdmin names the branch of a new
  /// one in [centerId]. The server's `Role` replaces every role the person had, so an edit sends it
  /// only when it differs from [previousRole].
  List<MapEntry<String, String>> toFields({
    int? id,
    int? centerId,
    Role? previousRole,
  }) => [
    if (id != null) MapEntry('Id', '$id'),
    MapEntry('FullName', fullName.trim()),
    MapEntry('PhoneNumber', normalizePhone(phone)),
    MapEntry('Address', address.trim()),
    if (id == null || role != previousRole)
      MapEntry('Role', '${EmployeeRoles.apiValue(role)}'),
    MapEntry('Gender', '${gender.value}'),
    if (birthday case final day?) MapEntry('Birthday', formatApiDate(day)),
    if (email.trim().isNotEmpty) MapEntry('Email', email.trim()),
    if (experience case final years?) MapEntry('Experience', '$years'),
    if (centerId != null && id == null) MapEntry('CenterId', '$centerId'),
    if (id != null && activeStatus != null)
      MapEntry('ActiveStatus', '${activeStatus!.value}'),
  ];
}

/// What the form checks before sending: the same rules as a teacher's, and the address.
abstract final class EmployeeFormRules {
  static const addressMax = 200;
  static const nameMax = MentorFormRules.nameMax;

  static bool validName(String raw) => MentorFormRules.validName(raw);
  static bool validPhone(String raw) => MentorFormRules.validPhone(raw);
  static bool validOptionalEmail(String raw) =>
      MentorFormRules.validOptionalEmail(raw);
  static bool validExperience(String raw) =>
      MentorFormRules.validExperience(raw);
  static int? parseExperience(String raw) =>
      MentorFormRules.parseExperience(raw);

  static bool validAddress(String raw) {
    final text = raw.trim();
    return text.isNotEmpty && text.length <= addressMax;
  }
}
