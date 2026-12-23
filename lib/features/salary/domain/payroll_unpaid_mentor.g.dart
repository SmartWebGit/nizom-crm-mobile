// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_unpaid_mentor.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollUnpaidMentor _$PayrollUnpaidMentorFromJson(Map<String, dynamic> json) =>
    _PayrollUnpaidMentor(
      mentorId: (json['mentorId'] as num?)?.toInt() ?? 0,
      fullName: trimmedString(json['fullName']),
      lessonCount: (json['lessonCount'] as num?)?.toInt() ?? 0,
      heldLessonCount: (json['heldLessonCount'] as num?)?.toInt() ?? 0,
      firstDate: parseDay(json['firstDate']),
      lastDate: parseDay(json['lastDate']),
      groupNames: json['groups'] == null
          ? const <String>[]
          : _readGroupNames(json['groups']),
    );
