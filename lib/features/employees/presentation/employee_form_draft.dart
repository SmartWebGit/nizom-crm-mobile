import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_form.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';

/// What the employee's form holds while it is filled: the text boxes and the picked values. The
/// form owns it and disposes of it.
class EmployeeFormDraft {
  EmployeeFormDraft(Employee? employee, Role? own)
    : name = TextEditingController(text: employee?.fullName),
      phone = TextEditingController(text: employee?.phone),
      email = TextEditingController(text: employee?.email),
      address = TextEditingController(text: employee?.address),
      experience = TextEditingController(
        text: employee?.experience?.toString(),
      ),
      // A new employee with a single allowed role gets it at once.
      role = employee?.role ?? EmployeeRoles.below(own).singleOrNull,
      gender = employee?.gender,
      birthday = employee?.birthday,
      status = employee?.activeStatus;

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController address;
  final TextEditingController experience;
  Role? role;
  Gender? gender;
  DateTime? birthday;
  GroupStatus? status;

  /// Everything the person can change, to compare with what the form was opened with.
  List<Object?> get values => [
    name.text,
    phone.text,
    email.text,
    address.text,
    experience.text,
    role,
    gender,
    birthday,
    status,
  ];

  EmployeeForm toForm(Role role, Gender gender) => EmployeeForm(
    fullName: name.text,
    phone: phone.text,
    gender: gender,
    birthday: birthday,
    email: email.text,
    address: address.text,
    role: role,
    experience: EmployeeFormRules.parseExperience(experience.text),
    activeStatus: status,
  );

  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    address.dispose();
    experience.dispose();
  }
}
