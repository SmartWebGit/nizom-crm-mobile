import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';

/// The signed-in user as `GET /api/User/me` returns it. Only the fields the app shows.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    this.username,
    this.email,
    this.phoneNumber,
    this.address,
    this.role,
    this.imageUrl,
    this.centerId,
    this.centerName,
    this.dateOfBirth,
    this.age,
    this.gender,
    this.activeStatus,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    // Age comes only from a valid birthday: the backend `age` of a placeholder date is nonsense.
    final birthDate = parseBirthday(json['dateOfBirth']);
    final parsedAge = ageFromBirthday(birthDate);
    return UserProfile(
      id: (json['userId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      username: _nonEmpty(json['username']),
      email: _nonEmpty(json['email']),
      phoneNumber: _nonEmpty(json['phoneNumber']),
      address: _nonEmpty(json['address']),
      role: Role.fromClaim(json['role'] as String?),
      imageUrl: Env.fileUrl(_nonEmpty(json['image'])),
      centerId: (json['centerId'] as num?)?.toInt(),
      centerName: _nonEmpty(json['centerName']),
      dateOfBirth: birthDate,
      age: parsedAge != null && parsedAge > 0 ? parsedAge : null,
      gender: Gender.fromValue(json['gender']),
      activeStatus: GroupStatus.fromValue(json['activeStatus']),
    );
  }

  final int id;
  final String fullName;
  final String? username;
  final String? email;
  final String? phoneNumber;
  final String? address;
  final Role? role;
  final String? imageUrl;
  final int? centerId;
  final String? centerName;
  final DateTime? dateOfBirth;
  final int? age;

  /// Parsed via [Gender.fromValue]; `null` when absent from `GET /User/me`.
  final Gender? gender;

  /// `0` = Active, `1` = Inactive, `2` = Completed (`ActiveStatus` on the backend).
  final GroupStatus? activeStatus;
}

String? _nonEmpty(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value.trim();
}
