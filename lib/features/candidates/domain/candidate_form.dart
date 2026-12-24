import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/utils/phone.dart';

/// A new application as `POST /api/candidates/public` takes it
/// (`nizom-docs/api/leads-candidates.md`). What was left empty is not sent.
class CandidateForm {
  const CandidateForm({
    required this.fullName,
    required this.phone,
    required this.age,
    required this.preferredTime,
    required this.knowledgeLevel,
    this.parentPhone = '',
    this.courseId,
    this.lessonTime = '',
    this.howFoundUs = '',
    this.notes = '',
  });

  final String fullName;
  final String phone;
  final int age;

  /// The part of the day and the level are always asked for, as on the web: the server is about to
  /// refuse an application without them (`nizom-docs/api/validation.md` §4).
  final PreferredTime preferredTime;
  final KnowledgeLevel knowledgeLevel;
  final String parentPhone;
  final int? courseId;

  /// The days and hours in the person's own words.
  final String lessonTime;
  final String howFoundUs;
  final String notes;

  /// The body for the branch [centerId] the application goes to.
  Map<String, Object> toJson({required int centerId}) => {
    'centerId': centerId,
    'fullName': fullName.trim(),
    'phoneNumber': normalizePhone(phone),
    'age': age,
    'preferredTime': preferredTime.value,
    'knowledgeLevel': knowledgeLevel.value,
    'courseId': ?courseId,
    if (parentPhone.trim().isNotEmpty)
      'parentPhoneNumber': normalizePhone(parentPhone),
    if (lessonTime.trim().isNotEmpty) 'lessonTime': lessonTime.trim(),
    if (howFoundUs.trim().isNotEmpty) 'howFoundUs': howFoundUs.trim(),
    if (notes.trim().isNotEmpty) 'notes': notes.trim(),
  };
}
