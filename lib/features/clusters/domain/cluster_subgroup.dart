import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

part 'cluster_subgroup.freezed.dart';
part 'cluster_subgroup.g.dart';

/// One subject of a cluster group: an ordinary group ([groupId] opens the group screen and the
/// journal) that hangs off a cluster instead of a course. Same shape as `ClusterSubgroup` in the
/// web's `types/clusterGroup.ts`.
@Freezed(toJson: false)
abstract class ClusterSubgroup with _$ClusterSubgroup {
  const factory ClusterSubgroup({
    /// The group's id: the same as in `/api/Group/{id}` and `/api/Journal/{id}`.
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(defaultValue: '') required String subjectName,
    @JsonKey(defaultValue: 0) required int subjectId,

    /// All the teachers, the main one first (`nizom-docs/api/clusters.md` §11).
    @JsonKey(readValue: _readMentors) @Default([]) List<GroupMentor> mentors,
    int? classroomId,
    String? classroomName,

    /// Kept by the staff's edit form, which would clear it if not sent back.
    String? description,
    @JsonKey(fromJson: _parseLessonDays) @Default({}) Set<Weekday> lessonDays,

    /// As the server sends it, `HH:mm:ss`.
    String? lessonStartTime,
    String? lessonEndTime,

    /// The lessons stand on picked dates, not on days of the week.
    @JsonKey(name: 'useExplicitLessonDates') @Default(false) bool byDates,

    /// The dates of the block are over and no new ones are set. The server says so of a group that
    /// was never activated as well, so look at [blockOver].
    @Default(false) bool scheduleExpired,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,

    /// The term of the subgroup, inside the cluster group's one; by dates: the first and the last
    /// of them.
    @JsonKey(fromJson: parseDate) DateTime? startDate,
    @JsonKey(fromJson: parseDate) DateTime? endDate,
    @JsonKey(name: 'photoPath', fromJson: fileUrl) String? imageUrl,
  }) = _ClusterSubgroup;

  const ClusterSubgroup._();

  factory ClusterSubgroup.fromJson(Map<String, dynamic> json) =>
      _$ClusterSubgroupFromJson(json);

  /// Never started: it has no journal yet.
  bool get notActivated => status == GroupStatus.inactive;

  bool get blockOver => scheduleExpired && !notActivated;

  /// What to call it among the subjects of the cluster.
  String get subject => subjectName.isEmpty ? name : subjectName;
}

/// The whole team; an older answer has only the main teacher (`mentorId`, `mentorName`).
Object? _readMentors(Map<dynamic, dynamic> json, String key) {
  final team = json['mentors'];
  if (team is List && team.isNotEmpty) {
    return team.whereType<Map<String, dynamic>>().toList();
  }
  final name = json['mentorName'] as String? ?? '';
  if (name.isEmpty) return null;
  return [
    {'id': json['mentorId'], 'fullName': name},
  ];
}

Set<Weekday> _parseLessonDays(Object? value) =>
    Weekday.parseList(value is String ? value : null);
