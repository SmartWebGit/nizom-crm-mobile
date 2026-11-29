import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';

/// One subject of a cluster group: an ordinary group ([groupId] opens the group screen and the
/// journal) that hangs off a cluster instead of a course. Same shape as `ClusterSubgroup` in the
/// web's `types/clusterGroup.ts`.
class ClusterSubgroup {
  const ClusterSubgroup({
    required this.groupId,
    required this.name,
    required this.subjectName,
    this.mentors = const [],
    this.classroomName,
    this.lessonDays = const {},
    this.lessonStartTime,
    this.byDates = false,
    this.scheduleExpired = false,
    this.status,
  });

  factory ClusterSubgroup.fromJson(Map<String, dynamic> json) =>
      ClusterSubgroup(
        groupId: (json['groupId'] as num?)?.toInt() ?? 0,
        name: json['name'] as String? ?? '',
        subjectName: json['subjectName'] as String? ?? '',
        mentors: _mentors(json),
        classroomName: json['classroomName'] as String?,
        lessonDays: Weekday.parseList(json['lessonDays'] as String?),
        lessonStartTime: json['lessonStartTime'] as String?,
        byDates: json['useExplicitLessonDates'] as bool? ?? false,
        scheduleExpired: json['scheduleExpired'] as bool? ?? false,
        status: GroupStatus.fromValue(json['status']),
      );

  /// The group's id: the same as in `/api/Group/{id}` and `/api/Journal/{id}`.
  final int groupId;
  final String name;
  final String subjectName;

  /// All the teachers, the main one first (`nizom-docs/api/clusters.md` §11).
  final List<GroupMentor> mentors;
  final String? classroomName;
  final Set<Weekday> lessonDays;

  /// As the server sends it, `HH:mm:ss`.
  final String? lessonStartTime;

  /// The lessons stand on picked dates, not on days of the week.
  final bool byDates;

  /// The dates of the block are over and no new ones are set. The server says so of a group that
  /// was never activated as well, so look at [blockOver].
  final bool scheduleExpired;
  final GroupStatus? status;

  /// Never started: it has no journal yet.
  bool get notActivated => status == GroupStatus.inactive;

  bool get blockOver => scheduleExpired && !notActivated;

  /// What to call it among the subjects of the cluster.
  String get subject => subjectName.isEmpty ? name : subjectName;

  /// The whole team; an older answer has only the main teacher.
  static List<GroupMentor> _mentors(Map<String, dynamic> json) {
    final team = json['mentors'];
    if (team is List && team.isNotEmpty) {
      return [
        for (final item in team.whereType<Map<String, dynamic>>())
          GroupMentor.fromJson(item),
      ];
    }
    final name = json['mentorName'] as String? ?? '';
    if (name.isEmpty) return const [];
    return [
      GroupMentor(id: (json['mentorId'] as num?)?.toInt() ?? 0, fullName: name),
    ];
  }
}
