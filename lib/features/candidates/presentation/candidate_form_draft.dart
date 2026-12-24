import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form_rules.dart';

/// What the form of a new application holds while it is filled: the text boxes and the picked
/// values. The sheet owns it and disposes of it.
class CandidateFormDraft {
  final name = TextEditingController();
  final phone = TextEditingController();
  final parentPhone = TextEditingController();
  final age = TextEditingController();
  final lessonTime = TextEditingController();
  final howFoundUs = TextEditingController();
  final notes = TextEditingController();
  int? courseId;
  PreferredTime? preferredTime;
  KnowledgeLevel? knowledgeLevel;

  late final List<TextEditingController> _boxes = [
    name,
    phone,
    parentPhone,
    age,
    lessonTime,
    howFoundUs,
    notes,
  ];

  /// Everything the person can change, to compare with what the form was opened with.
  List<Object?> get values => [
    for (final box in _boxes) box.text,
    courseId,
    preferredTime,
    knowledgeLevel,
  ];

  /// The form to send, or `null` while the age or one of the two picks is missing.
  CandidateForm? toForm() {
    final years = CandidateFormRules.age(age.text);
    final time = preferredTime;
    final level = knowledgeLevel;
    if (years == null || time == null || level == null) return null;
    return CandidateForm(
      fullName: name.text,
      phone: phone.text,
      age: years,
      preferredTime: time,
      knowledgeLevel: level,
      parentPhone: parentPhone.text,
      courseId: courseId,
      lessonTime: lessonTime.text,
      howFoundUs: howFoundUs.text,
      notes: notes.text,
    );
  }

  void dispose() {
    for (final box in _boxes) {
      box.dispose();
    }
  }
}
