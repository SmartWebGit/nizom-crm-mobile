// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  id: (json['userId'] as num?)?.toInt() ?? 0,
  fullName: json['fullName'] as String? ?? '',
  username: nonEmptyString(json['username']),
  email: nonEmptyString(json['email']),
  phoneNumber: nonEmptyString(json['phoneNumber']),
  address: nonEmptyString(json['address']),
  role: _parseRole(json['role']),
  imageUrl: fileUrl(json['image']),
  centerId: (json['centerId'] as num?)?.toInt(),
  centerName: nonEmptyString(json['centerName']),
  dateOfBirth: parseBirthday(json['dateOfBirth']),
  age: _parseAge(_readBirthday(json, 'age')),
  gender: Gender.fromValue(json['gender']),
  activeStatus: GroupStatus.fromValue(json['activeStatus']),
);
