// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Employee _$EmployeeFromJson(Map<String, dynamic> json) => _Employee(
  id: (json['id'] as num?)?.toInt() ?? 0,
  fullName: json['fullName'] as String? ?? '',
  username: nonEmptyString(json['username']),
  email: nonEmptyString(json['email']),
  address: nonEmptyString(json['address']),
  phone: nonEmptyString(json['phoneNumber']),
  role: _role(json['role']),
  birthday: parseBirthday(json['birthday']),
  experience: (json['experience'] as num?)?.toInt(),
  gender: Gender.fromValue(json['gender']),
  activeStatus: GroupStatus.fromValue(json['activeStatus']),
  imageUrl: fileUrl(json['imagePath']),
  documentPath: nonEmptyString(json['documentPath']),
  centerId: (json['centerId'] as num?)?.toInt(),
  centerName: nonEmptyString(json['centerName']),
);
