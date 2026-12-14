// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mentor_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MentorProfile _$MentorProfileFromJson(Map<String, dynamic> json) =>
    _MentorProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      email: nonEmptyString(json['email']),
      phone: nonEmptyString(json['phone']),
      address: nonEmptyString(json['address']),
      birthday: parseBirthday(json['birthday']),
      experience: (json['experience'] as num?)?.toInt(),
      gender: Gender.fromValue(json['gender']),
      activeStatus: GroupStatus.fromValue(json['activeStatus']),
      imageUrl: fileUrl(json['imagePath']),
      hasDocument: json['document'] == null
          ? false
          : _hasDocument(json['document']),
      centerId: (json['centerId'] as num?)?.toInt(),
      username: nonEmptyString(json['username']),
      centerName: nonEmptyString(json['centerName']),
      groupsCount: (json['groupsCount'] as num?)?.toInt(),
      studentsCount: (json['studentsCount'] as num?)?.toInt(),
      hasActiveContract: json['hasActiveContract'] as bool?,
    );
