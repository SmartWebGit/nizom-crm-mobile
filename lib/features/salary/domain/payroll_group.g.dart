// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollGroupStudent _$PayrollGroupStudentFromJson(Map<String, dynamic> json) =>
    _PayrollGroupStudent(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      name: trimmedString(json['studentName']),
      imageUrl: fileUrl(json['profileImage']),
      expectedAmount: json['expectedAmount'] as num? ?? 0,
      actualPaid: json['actualPaid'] as num? ?? 0,
      balance: json['balance'] as num? ?? 0,
      paymentStatus: PaymentStatus.fromValue(json['paymentStatus']),
      isActive: json['isActive'] as bool? ?? true,
    );

_PayrollGroup _$PayrollGroupFromJson(
  Map<String, dynamic> json,
) => _PayrollGroup(
  id: (json['groupId'] as num?)?.toInt() ?? 0,
  name: trimmedString(json['groupName']),
  courseName: nonEmptyString(json['courseName']),
  lessonTime: nonEmptyString(json['lessonTime']),
  isCluster: json['isCluster'] as bool? ?? false,
  actualCollected: json['actualCollected'] as num? ?? 0,
  expectedAmount: json['expectedAmount'] as num? ?? 0,
  collectionPercentage: json['collectionPercentage'] as num? ?? 0,
  calculatedHours: json['calculatedHours'] as num? ?? 0,
  lessonsTaughtByMentor: (json['lessonsTaughtByMentor'] as num?)?.toInt() ?? 0,
  totalLessonsInGroup: (json['totalLessonsInGroup'] as num?)?.toInt() ?? 0,
  lessonDates: json['lessonDates'] == null
      ? const <DateTime>[]
      : _days(json['lessonDates']),
  unconfirmedLessonCount:
      (json['unconfirmedLessonCount'] as num?)?.toInt() ?? 0,
  unconfirmedLessonDates: json['unconfirmedLessonDates'] == null
      ? const <DateTime>[]
      : _days(json['unconfirmedLessonDates']),
  students:
      (objectList(json, 'students') as List<dynamic>?)
          ?.map((e) => PayrollGroupStudent.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PayrollGroupStudent>[],
);
