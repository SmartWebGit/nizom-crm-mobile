// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'candidate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Candidate _$CandidateFromJson(Map<String, dynamic> json) => _Candidate(
  id: (json['id'] as num?)?.toInt() ?? 0,
  fullName: trimmedString(json['fullName']),
  phoneNumber: nonEmptyString(json['phoneNumber']),
  parentPhoneNumber: nonEmptyString(json['parentPhoneNumber']),
  age: _positiveInt(json['age']),
  courseName: nonEmptyString(json['courseName']),
  preferredTime: PreferredTime.fromValue(json['preferredTime']),
  knowledgeLevel: KnowledgeLevel.fromValue(json['knowledgeLevel']),
  status: _status(json['status']),
  lessonTime: nonEmptyString(json['lessonTime']),
  howFoundUs: nonEmptyString(json['howFoundUs']),
  notes: nonEmptyString(json['notes']),
  createdAt: parseDate(json['createdAt']),
);
