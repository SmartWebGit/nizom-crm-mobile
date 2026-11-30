import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'group.freezed.dart';
part 'group.g.dart';

@freezed
abstract class GroupMentor with _$GroupMentor {
  const factory GroupMentor({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
  }) = _GroupMentor;

  factory GroupMentor.fromJson(Map<String, dynamic> json) =>
      _$GroupMentorFromJson(json);

  /// A group without a mentor in the answer: nothing to show, nothing to open.
  static const none = GroupMentor(id: 0, fullName: '');
}

@freezed
abstract class GroupClassroom with _$GroupClassroom {
  const factory GroupClassroom({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(defaultValue: 0) required int capacity,
  }) = _GroupClassroom;

  factory GroupClassroom.fromJson(Map<String, dynamic> json) =>
      _$GroupClassroomFromJson(json);
}

/// A group as `GET /api/Group/paginated` and `GET /api/Group/{id}` return it (the fields the app
/// shows; same shape as `Group` in the web's `types/group.ts`).
@freezed
abstract class Group with _$Group {
  const factory Group({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(fromJson: _mentor) required GroupMentor mentor,
    @JsonKey(fromJson: _lessonDays) required Set<Weekday> lessonDays,
    @JsonKey(fromJson: shortTime) required String lessonStartTime,
    @JsonKey(fromJson: shortTime) required String lessonEndTime,
    @JsonKey(defaultValue: 0) required int currentWeek,
    @JsonKey(defaultValue: 0) required int totalWeeks,

    /// For a cluster subgroup this is the whole cluster group's roster.
    @JsonKey(defaultValue: 0) required int currentStudentsCount,
    @JsonKey(defaultValue: false) required bool isCluster,
    @JsonKey(fromJson: nonEmptyString) String? description,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,
    @JsonKey(fromJson: parseDate) DateTime? startDate,
    @JsonKey(fromJson: parseDate) DateTime? endDate,

    /// `null` for a cluster subgroup (it hangs off a cluster, not a course).
    @JsonKey(readValue: _readCourseName) String? courseName,
    String? clusterGroupName,
    @JsonKey(name: 'imagePath', fromJson: fileUrl) String? imageUrl,
    @JsonKey(fromJson: _classroom) GroupClassroom? classroom,
  }) = _Group;

  const Group._();

  factory Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);

  String get timeRange => '$lessonStartTime — $lessonEndTime';

  /// 0..1; 0 when the course length is unknown.
  double get progress =>
      totalWeeks <= 0 ? 0 : (currentWeek / totalWeeks).clamp(0.0, 1.0);

  int get progressPercent => (progress * 100).round();
}

GroupMentor _mentor(Object? value) {
  final json = jsonObject(value);
  return json == null ? GroupMentor.none : GroupMentor.fromJson(json);
}

GroupClassroom? _classroom(Object? value) {
  final json = jsonObject(value);
  return json == null ? null : GroupClassroom.fromJson(json);
}

Set<Weekday> _lessonDays(Object? value) => Weekday.parseList(value as String?);

/// `course.courseName`: the API nests it.
Object? _readCourseName(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json['course'])?['courseName'];
