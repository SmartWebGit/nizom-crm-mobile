// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mentor_dashboard.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MentorDashboardStats _$MentorDashboardStatsFromJson(
  Map<String, dynamic> json,
) => _MentorDashboardStats(
  totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
  activeGroups: (json['activeGroups'] as num?)?.toInt() ?? 0,
  completedLessons: (json['completedLessons'] as num?)?.toInt() ?? 0,
  averageRating: (json['averageRating'] as num?)?.toDouble(),
);

_MentorDashboardGroup _$MentorDashboardGroupFromJson(
  Map<String, dynamic> json,
) => _MentorDashboardGroup(
  groupId: (json['groupId'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  courseName: json['courseName'] as String? ?? '',
  lessonDays: json['lessonDays'] as String? ?? '',
  startTime: json['startTime'] as String? ?? '',
  endTime: json['endTime'] as String? ?? '',
  studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
  status: GroupStatus.fromValue(json['status']),
  classroomName: nonEmptyString(json['classroomName']),
);

_MentorDashboardLesson _$MentorDashboardLessonFromJson(
  Map<String, dynamic> json,
) => _MentorDashboardLesson(
  lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
  groupId: (json['groupId'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
  absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
  topic: nonEmptyString(json['topic']),
  lessonDate: parseDate(json['lessonDate']),
);

_MentorSalaryItem _$MentorSalaryItemFromJson(Map<String, dynamic> json) =>
    _MentorSalaryItem(
      payrollRecordId:
          (_readRecordId(json, 'payrollRecordId') as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 1,
      year: (json['year'] as num?)?.toInt() ?? 2026,
      amount: _readAmount(json, 'amount') as num? ?? 0,
      status: PayrollStatus.fromValue(json['status']),
      paidDate: parseDate(json['paidDate']),
      centerName: nonEmptyString(json['centerName']),
      summaryText: nonEmptyString(json['summaryText']),
    );

_MentorScheduleItem _$MentorScheduleItemFromJson(Map<String, dynamic> json) =>
    _MentorScheduleItem(
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      classroomName: nonEmptyString(json['classroomName']),
    );

_MentorActivityItem _$MentorActivityItemFromJson(Map<String, dynamic> json) =>
    _MentorActivityItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      description: nonEmptyString(json['description']),
      createdAt: parseDate(json['createdAt']),
      subjectType: nonEmptyString(json['subjectType']),
      subjectId: (json['subjectId'] as num?)?.toInt(),
      relatedEntityType: nonEmptyString(json['relatedEntityType']),
      relatedEntityId: (json['relatedEntityId'] as num?)?.toInt(),
    );

_MentorDashboard _$MentorDashboardFromJson(
  Map<String, dynamic> json,
) => _MentorDashboard(
  stats: _readObject(json, 'stats') == null
      ? const MentorDashboardStats()
      : MentorDashboardStats.fromJson(
          _readObject(json, 'stats') as Map<String, dynamic>,
        ),
  groups:
      (objectList(json, 'groups') as List<dynamic>?)
          ?.map((e) => MentorDashboardGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  recentLessons:
      (objectList(json, 'recentLessons') as List<dynamic>?)
          ?.map(
            (e) => MentorDashboardLesson.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  salaryHistory:
      (objectList(json, 'salaryHistory') as List<dynamic>?)
          ?.map((e) => MentorSalaryItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  totalPaid: json['totalPaid'] as num? ?? 0,
  weeklySchedule:
      (objectList(json, 'weeklySchedule') as List<dynamic>?)
          ?.map((e) => MentorScheduleItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  recentActivities:
      (objectList(json, 'recentActivities') as List<dynamic>?)
          ?.map((e) => MentorActivityItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);
