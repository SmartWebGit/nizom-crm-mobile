import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';

/// What the teacher's form holds while it is filled: the text boxes and the picked values. The
/// form owns it and disposes of it.
class MentorFormDraft {
  MentorFormDraft(MentorProfile? mentor)
    : name = TextEditingController(text: mentor?.fullName),
      phone = TextEditingController(text: mentor?.phone),
      email = TextEditingController(text: mentor?.email),
      address = TextEditingController(text: mentor?.address),
      experience = TextEditingController(text: mentor?.experience?.toString()),
      gender = mentor?.gender,
      birthday = mentor?.birthday,
      status = mentor?.activeStatus;

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController address;
  final TextEditingController experience;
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
    gender,
    birthday,
    status,
  ];

  MentorForm toForm(Gender gender) => MentorForm(
    fullName: name.text,
    phone: phone.text,
    gender: gender,
    birthday: birthday,
    email: email.text,
    address: address.text,
    experience: MentorFormRules.parseExperience(experience.text),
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
