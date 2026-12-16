import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';

/// One group's lesson of the day with its marks (`GET /api/Dashboard/daily-group-attendance`,
/// `nizom-docs/api/dashboard.md`). Students not marked yet are in none of the counts.
class GroupAttendance {
  const GroupAttendance({
    required this.groupId,
    required this.groupName,
    required this.isCluster,
    required this.startTime,
    required this.endTime,
    required this.total,
    required this.arrived,
    required this.late,
    required this.absent,
    required this.absentStudents,
    this.courseName,
  });

  final int groupId;
  final String groupName;
  final String? courseName;
  final bool isCluster;
  final String startTime;
  final String endTime;
  final int total;

  /// Present and late together.
  final int arrived;
  final int late;
  final int absent;
  final List<AbsentStudent> absentStudents;

  int get unmarked => (total - arrived - absent).clamp(0, total);

  factory GroupAttendance.fromJson(Map<String, dynamic> json) {
    final name = trimmedString(json['groupName']);
    return GroupAttendance(
      groupId: looseInt(json['groupId']) ?? 0,
      groupName: name,
      courseName: nonEmptyString(json['courseName']),
      isCluster: json['isCluster'] == true,
      startTime: shortTime(json['lessonStartTime']),
      endTime: shortTime(json['lessonEndTime']),
      total: looseInt(json['totalStudents']) ?? 0,
      arrived: looseInt(json['arrivedCount']) ?? 0,
      late: looseInt(json['lateCount']) ?? 0,
      absent: looseInt(json['absentCount']) ?? 0,
      absentStudents: [
        for (final row in json['absentStudents'] as List? ?? const [])
          if (row is Map<String, dynamic>)
            AbsentStudent.fromJson(row).copyWith(groupName: name),
      ],
    );
  }
}

/// The day's totals and every group whose lesson started.
class DayGroupAttendance {
  const DayGroupAttendance({required this.summary, required this.groups});

  final DayAttendanceSummary summary;
  final List<GroupAttendance> groups;

  /// Reads `data` of the answer.
  factory DayGroupAttendance.fromJson(Map<String, dynamic> json) {
    final summary = jsonObject(json['summary']);
    return DayGroupAttendance(
      summary: summary == null
          ? const DayAttendanceSummary()
          : DayAttendanceSummary.fromJson(summary),
      groups: [
        for (final item in json['items'] as List? ?? const [])
          if (item is Map<String, dynamic>) GroupAttendance.fromJson(item),
      ],
    );
  }
}
