// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_attendance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DayAttendanceSummary _$DayAttendanceSummaryFromJson(
  Map<String, dynamic> json,
) => _DayAttendanceSummary(
  totalEligibleGroups: (json['totalEligibleGroups'] as num?)?.toInt() ?? 0,
  totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
  totalArrived: (json['totalArrived'] as num?)?.toInt() ?? 0,
  totalLate: (json['totalLate'] as num?)?.toInt() ?? 0,
  totalAbsent: (json['totalAbsent'] as num?)?.toInt() ?? 0,
);

_AbsentStudent _$AbsentStudentFromJson(Map<String, dynamic> json) =>
    _AbsentStudent(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: nonEmptyString(json['phoneNumber']),
      consecutiveAbsentDays:
          (json['consecutiveAbsentDays'] as num?)?.toInt() ?? 1,
      groupName: json['groupName'] as String? ?? '',
    );
