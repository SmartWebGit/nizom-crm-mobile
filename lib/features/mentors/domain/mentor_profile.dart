import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'mentor_profile.freezed.dart';
part 'mentor_profile.g.dart';

/// A teacher as the staff see them: a row of `GET /api/Mentor/paginated` or the card of
/// `GET /api/Mentor/{id}` (`nizom-docs/api/mentors.md`, "Учитель"). The counters, the branch name
/// and the contract flag come only in the list, the login only in the card.
@Freezed(toJson: false)
abstract class MentorProfile with _$MentorProfile {
  const factory MentorProfile({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? email,
    @JsonKey(fromJson: nonEmptyString) String? phone,
    @JsonKey(fromJson: nonEmptyString) String? address,
    @JsonKey(fromJson: parseBirthday) DateTime? birthday,

    /// Years of work, as the person entered it.
    int? experience,
    @JsonKey(fromJson: Gender.fromValue) Gender? gender,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,

    /// Where the server keeps the document, `null` without one; the file itself comes from
    /// `GET /Mentor/document/{id}`.
    @JsonKey(name: 'document', fromJson: nonEmptyString) String? documentPath,
    int? centerId,
    @JsonKey(fromJson: nonEmptyString) String? username,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    int? groupsCount,
    int? studentsCount,

    /// A payroll contract is in force today; `null` outside the list.
    bool? hasActiveContract,
  }) = _MentorProfile;

  factory MentorProfile.fromJson(Map<String, dynamic> json) =>
      _$MentorProfileFromJson(json);
}
