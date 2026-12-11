import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'candidate.freezed.dart';
part 'candidate.g.dart';

/// An application to study, from `GET /api/candidates` (`nizom-docs/api/leads-candidates.md`):
/// filled in by the person on the site, or by the staff for a walk-in or a call.
@Freezed(toJson: false)
abstract class Candidate with _$Candidate {
  const factory Candidate({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(fromJson: trimmedString) required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,
    @JsonKey(fromJson: nonEmptyString) String? parentPhoneNumber,
    @JsonKey(fromJson: _positiveInt) int? age,
    @JsonKey(fromJson: nonEmptyString) String? courseName,
    @JsonKey(fromJson: PreferredTime.fromValue) PreferredTime? preferredTime,
    @JsonKey(fromJson: KnowledgeLevel.fromValue) KnowledgeLevel? knowledgeLevel,
    @JsonKey(fromJson: _status) required CandidateStatus status,
    @JsonKey(fromJson: nonEmptyString) String? lessonTime,
    @JsonKey(fromJson: nonEmptyString) String? howFoundUs,
    @JsonKey(fromJson: nonEmptyString) String? notes,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,
  }) = _Candidate;

  factory Candidate.fromJson(Map<String, dynamic> json) =>
      _$CandidateFromJson(json);
}

int? _positiveInt(Object? value) {
  final number = looseInt(value);
  return number != null && number > 0 ? number : null;
}

/// An unknown status reads as a new one: nobody has handled it in the app's words yet.
CandidateStatus _status(Object? value) =>
    CandidateStatus.fromValue(value) ?? CandidateStatus.fresh;
