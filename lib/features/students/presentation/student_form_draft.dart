import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_prefill.dart';
import 'package:nizom_crm_mobile/features/students/presentation/guardian_draft.dart';

/// What the student form holds while it is filled: the text boxes and the picked values. The form
/// owns it and disposes of it.
class StudentFormDraft {
  /// The fields of [student] to edit, or what is known of a new one ([prefill]).
  StudentFormDraft(StudentProfileDetail? student, {StudentPrefill? prefill})
    : name = TextEditingController(
        text: student?.fullName ?? prefill?.fullName,
      ),
      phone = TextEditingController(text: student?.phone ?? prefill?.phone),
      email = TextEditingController(text: student?.email),
      address = TextEditingController(text: student?.address),
      gender = student?.gender,
      birthday = student?.birthday,
      status = student?.activeStatus,
      guardians = [
        for (final guardian in student?.guardians ?? const <StudentGuardian>[])
          GuardianDraft(
            phone: guardian.phoneNumber,
            relation: GuardianRelation.fromName(guardian.relation),
          ),
        // The application does not say which parent it is: the person at the desk picks.
        if (prefill?.parentPhone case final parentPhone?)
          GuardianDraft(phone: parentPhone, relation: GuardianRelation.other),
      ];

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController address;
  Gender? gender;
  DateTime? birthday;
  GroupStatus? status;
  final List<GuardianDraft> guardians;

  /// Everything the person can change, to compare with what the form was opened with.
  List<Object?> get values => [
    name.text,
    phone.text,
    email.text,
    address.text,
    gender,
    birthday,
    status,
    for (final draft in guardians) ...[draft.phone.text, draft.relation],
  ];

  StudentForm toForm(Gender gender) => StudentForm(
    fullName: name.text,
    phone: phone.text,
    gender: gender,
    birthday: birthday,
    email: email.text,
    address: address.text,
    guardians: [for (final draft in guardians) draft.toInput()],
    activeStatus: status,
  );

  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    address.dispose();
    for (final draft in guardians) {
      draft.dispose();
    }
  }
}
