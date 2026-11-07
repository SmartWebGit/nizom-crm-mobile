import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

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
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['userId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      username: json['username'] as String?,
      email: _nonEmpty(json['email']),
      phoneNumber: _nonEmpty(json['phoneNumber']),
      address: _nonEmpty(json['address']),
      role: Role.fromClaim(json['role'] as String?),
      imageUrl: Env.fileUrl(_nonEmpty(json['image'])),
      centerId: (json['centerId'] as num?)?.toInt(),
      centerName: _nonEmpty(json['centerName']),
      dateOfBirth: parseDate(json['dateOfBirth']),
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
}

String? _nonEmpty(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}
