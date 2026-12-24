// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_birthday.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StaffBirthday _$StaffBirthdayFromJson(Map<String, dynamic> json) =>
    _StaffBirthday(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      dateOfBirth: parseBirthday(json['dateOfBirth']),
      role: _readRole(json['role']),
      phoneNumber: nonEmptyString(json['phoneNumber']),
      imageUrl: fileUrl(json['image']),
    );
