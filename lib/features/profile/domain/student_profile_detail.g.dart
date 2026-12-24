// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_profile_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentProfileDetail _$StudentProfileDetailFromJson(
  Map<String, dynamic> json,
) => _StudentProfileDetail(
  id: (json['id'] as num?)?.toInt() ?? 0,
  fullName: json['fullName'] as String? ?? '',
  email: nonEmptyString(json['email']),
  phone: nonEmptyString(json['phone']),
  address: nonEmptyString(json['address']),
  birthday: parseBirthday(json['birthday']),
  gender: Gender.fromValue(json['gender']),
  username: nonEmptyString(json['username']),
  imageUrl: fileUrl(json['imagePath']),
  documentPath: nonEmptyString(json['document']),
  centerName: nonEmptyString(json['centerName']),
  createdAt: parseDate(json['createdAt']),
  activeStatus: GroupStatus.fromValue(json['activeStatus']),
  guardians:
      (objectList(json, 'guardians') as List<dynamic>?)
          ?.map((e) => StudentGuardian.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

_StudentGuardian _$StudentGuardianFromJson(Map<String, dynamic> json) =>
    _StudentGuardian(
      phoneNumber: json['phoneNumber'] as String? ?? '',
      relation: _parseRelation(json['relation']),
      id: (json['id'] as num?)?.toInt(),
    );
