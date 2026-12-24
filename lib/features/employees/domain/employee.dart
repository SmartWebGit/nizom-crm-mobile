import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'employee.freezed.dart';
part 'employee.g.dart';

/// An employee: a login with the role Admin, Manager or "Other" (`GET /api/Employees`,
/// `nizom-docs/api/users-employees.md`, "Сотрудник"). `id` is the login's own id.
@Freezed(toJson: false)
abstract class Employee with _$Employee {
  const factory Employee({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? username,
    @JsonKey(fromJson: nonEmptyString) String? email,
    @JsonKey(fromJson: nonEmptyString) String? address,
    @JsonKey(name: 'phoneNumber', fromJson: nonEmptyString) String? phone,

    /// The senior role of the employee, by its name (`Admin`, `Manager`, `User`...).
    @JsonKey(fromJson: _role) Role? role,
    @JsonKey(fromJson: parseBirthday) DateTime? birthday,
    int? experience,
    @JsonKey(fromJson: Gender.fromValue) Gender? gender,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,

    /// Where the server keeps the document (a copy of the passport, a diploma); `null` without one.
    @JsonKey(fromJson: nonEmptyString) String? documentPath,
    int? centerId,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
  }) = _Employee;

  factory Employee.fromJson(Map<String, dynamic> json) =>
      _$EmployeeFromJson(json);
}

Role? _role(Object? value) => Role.fromClaim(nonEmptyString(value));
