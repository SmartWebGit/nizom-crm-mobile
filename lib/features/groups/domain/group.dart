import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

import 'package:nizom_crm_mobile/core/enums/group_status.dart';

class GroupMentor {
  const GroupMentor({required this.id, required this.fullName});

  factory GroupMentor.fromJson(Map<String, dynamic> json) => GroupMentor(
    id: (json['id'] as num?)?.toInt() ?? 0,
    fullName: json['fullName'] as String? ?? '',
  );

  final int id;
  final String fullName;
}

class GroupClassroom {
  const GroupClassroom({
    required this.id,
    required this.name,
    required this.capacity,
  });

  factory GroupClassroom.fromJson(Map<String, dynamic> json) => GroupClassroom(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    capacity: (json['capacity'] as num?)?.toInt() ?? 0,
  );

  final int id;
  final String name;
  final int capacity;
}

/// A group as `GET /api/Group/paginated` and `GET /api/Group/{id}` return it (the fields the app
/// shows; same shape as `Group` in the web's `types/group.ts`).
class Group {
  const Group({
    required this.id,
    required this.name,
    required this.mentor,
    required this.lessonDays,
    required this.lessonStartTime,
    required this.lessonEndTime,
    required this.currentWeek,
    required this.totalWeeks,
    required this.currentStudentsCount,
    required this.isCluster,
    this.description,
    this.status,
    this.startDate,
    this.endDate,
    this.courseName,
    this.clusterGroupName,
    this.imageUrl,
    this.classroom,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    final course = json['course'];
    final classroom = json['classroom'];
    final mentor = json['mentor'];
    return Group(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: _nonEmpty(json['description']),
      status: GroupStatus.fromValue(json['status']),
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      mentor: mentor is Map<String, dynamic>
          ? GroupMentor.fromJson(mentor)
          : const GroupMentor(id: 0, fullName: ''),
      courseName: course is Map<String, dynamic>
          ? course['courseName'] as String?
          : null,
      isCluster: json['isCluster'] as bool? ?? false,
      clusterGroupName: json['clusterGroupName'] as String?,
      imageUrl: Env.fileUrl(_nonEmpty(json['imagePath'])),
      currentWeek: (json['currentWeek'] as num?)?.toInt() ?? 0,
      totalWeeks: (json['totalWeeks'] as num?)?.toInt() ?? 0,
      currentStudentsCount:
          (json['currentStudentsCount'] as num?)?.toInt() ?? 0,
      classroom: classroom is Map<String, dynamic>
          ? GroupClassroom.fromJson(classroom)
          : null,
      lessonDays: Weekday.parseList(json['lessonDays'] as String?),
      lessonStartTime: _shortTime(json['lessonStartTime']),
      lessonEndTime: _shortTime(json['lessonEndTime']),
    );
  }

  final int id;
  final String name;
  final String? description;
  final GroupStatus? status;
  final DateTime? startDate;
  final DateTime? endDate;
  final GroupMentor mentor;

  /// `null` for a cluster subgroup (it hangs off a cluster, not a course).
  final String? courseName;
  final bool isCluster;
  final String? clusterGroupName;
  final String? imageUrl;
  final int currentWeek;
  final int totalWeeks;

  /// For a cluster subgroup this is the whole cluster group's roster.
  final int currentStudentsCount;
  final GroupClassroom? classroom;
  final Set<Weekday> lessonDays;

  /// `HH:mm`.
  final String lessonStartTime;
  final String lessonEndTime;

  String get timeRange => '$lessonStartTime — $lessonEndTime';

  /// 0..1; 0 when the course length is unknown.
  double get progress =>
      totalWeeks <= 0 ? 0 : (currentWeek / totalWeeks).clamp(0.0, 1.0);

  int get progressPercent => (progress * 100).round();
}

String? _nonEmpty(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}

/// `18:00:00` -> `18:00`.
String _shortTime(Object? value) {
  if (value is! String) return '';
  return value.length >= 5 ? value.substring(0, 5) : value;
}
