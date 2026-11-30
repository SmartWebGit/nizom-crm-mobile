import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// The signed-in user as `GET /api/User/me` returns it. Only the fields the app shows.
@Freezed(toJson: false)
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    @JsonKey(name: 'userId', defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? username,
    @JsonKey(fromJson: nonEmptyString) String? email,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,
    @JsonKey(fromJson: nonEmptyString) String? address,
    @JsonKey(fromJson: _parseRole) Role? role,
    @JsonKey(name: 'image', fromJson: fileUrl) String? imageUrl,
    int? centerId,
    @JsonKey(fromJson: nonEmptyString) String? centerName,
    @JsonKey(fromJson: parseBirthday) DateTime? dateOfBirth,

    /// Only from a valid birthday: the backend `age` of a placeholder date is nonsense.
    @JsonKey(readValue: _readBirthday, fromJson: _parseAge) int? age,

    /// Parsed via [Gender.fromValue]; `null` when absent from `GET /User/me`.
    @JsonKey(fromJson: Gender.fromValue) Gender? gender,

    /// `0` = Active, `1` = Inactive, `2` = Completed (`ActiveStatus` on the backend).
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? activeStatus,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

Role? _parseRole(Object? value) =>
    Role.fromClaim(value is String ? value : null);

Object? _readBirthday(Map<dynamic, dynamic> json, String key) =>
    json['dateOfBirth'];

int? _parseAge(Object? birthday) {
  final age = ageFromBirthday(parseBirthday(birthday));
  return age != null && age > 0 ? age : null;
}
