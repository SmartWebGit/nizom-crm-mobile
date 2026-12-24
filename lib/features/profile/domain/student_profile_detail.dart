import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'student_profile_detail.freezed.dart';
part 'student_profile_detail.g.dart';

/// The student card (`GET /api/Student/{id}`): who they are and their guardians.
@Freezed(toJson: false)
abstract class StudentProfileDetail with _$StudentProfileDetail {
  const factory StudentProfileDetail({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? email,
    @JsonKey(fromJson: nonEmptyString) String? phone,
    @JsonKey(fromJson: nonEmptyString) String? address,
    @JsonKey(fromJson: parseBirthday) DateTime? birthday,
    @JsonKey(fromJson: Gender.fromValue) Gender? gender,
    @JsonKey(fromJson: nonEmptyString) String? username,

    /// The photo: from the login, else from the student's card.
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,

    /// Where the server keeps the document, `null` without one; the file itself comes from
    /// `GET /Student/document/{id}` (the staff and the student, not a mentor).
    @JsonKey(name: 'document', fromJson: nonEmptyString) String? documentPath,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,

    /// `0` Active, `1` Inactive, `2` Completed (`ActiveStatus`): set by hand only, never on its
    /// own (`nizom-docs/api/students.md` §6).
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,
    @JsonKey(readValue: objectList)
    @Default([])
    List<StudentGuardian> guardians,
  }) = _StudentProfileDetail;

  factory StudentProfileDetail.fromJson(Map<String, dynamic> json) =>
      _$StudentProfileDetailFromJson(json);
}

/// A parent or other contact of the student.
@Freezed(toJson: false)
abstract class StudentGuardian with _$StudentGuardian {
  const factory StudentGuardian({
    @JsonKey(defaultValue: '') required String phoneNumber,

    /// The backend's relation name (`Mother`, `Father`, ...); `Other` when missing.
    @JsonKey(fromJson: _parseRelation) required String relation,
    int? id,
  }) = _StudentGuardian;

  factory StudentGuardian.fromJson(Map<String, dynamic> json) =>
      _$StudentGuardianFromJson(json);
}

String _parseRelation(Object? value) => value?.toString() ?? 'Other';
