import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/guardian_relation.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';

/// One parent being typed in the student form: the phone's text box and who they are. The form
/// owns it and disposes of it.
class GuardianDraft {
  GuardianDraft({String phone = '', this.relation = GuardianRelation.mother})
    : phone = TextEditingController(text: phone);

  final TextEditingController phone;
  GuardianRelation relation;

  GuardianInput toInput() =>
      GuardianInput(phone: phone.text, relation: relation);

  void dispose() => phone.dispose();
}
