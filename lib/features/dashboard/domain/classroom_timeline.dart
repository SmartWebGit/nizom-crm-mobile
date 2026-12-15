import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A lesson in a room on the day (`GET /api/Schedule/timeline`, `nizom-docs/api/classrooms-schedule.md`).
class TimelineLesson {
  const TimelineLesson({
    required this.groupId,
    required this.groupName,
    required this.startTime,
    required this.endTime,
    required this.isConflict,
    this.courseName,
    this.mentorName,
    this.conflictGroupNames = const [],
    this.isCluster = false,
    this.clusterGroupId,
  });

  final int groupId;
  final String groupName;
  final String? courseName;
  final String? mentorName;
  final String startTime;
  final String endTime;

  /// Overlaps another lesson in the same room.
  final bool isConflict;
  final List<String> conflictGroupNames;
  final bool isCluster;
  final int? clusterGroupId;

  factory TimelineLesson.fromJson(Map<String, dynamic> json) => TimelineLesson(
    groupId: looseInt(json['groupId']) ?? 0,
    groupName: trimmedString(json['groupName']),
    courseName: nonEmptyString(json['courseName']),
    mentorName: nonEmptyString(json['mentorName']),
    startTime: shortTime(json['startTime']),
    endTime: shortTime(json['endTime']),
    isConflict: json['isConflict'] == true,
    conflictGroupNames: [
      for (final name in json['conflictGroupNames'] as List? ?? const [])
        ?nonEmptyString(name),
    ],
    isCluster: json['isCluster'] == true,
    clusterGroupId: looseInt(json['clusterGroupId']),
  );
}

/// An active room of the branch and its lessons that day, by time.
class TimelineClassroom {
  const TimelineClassroom({
    required this.name,
    required this.isAvailableNow,
    required this.lessons,
    this.capacity,
  });

  final String name;
  final int? capacity;

  /// No lesson in it this minute (for another day: at the start of the day).
  final bool isAvailableNow;
  final List<TimelineLesson> lessons;

  factory TimelineClassroom.fromJson(Map<String, dynamic> json) =>
      TimelineClassroom(
        name: trimmedString(json['name']),
        capacity: looseInt(json['capacity']),
        isAvailableNow: json['isAvailableNow'] == true,
        lessons: [
          for (final item in json['lessons'] as List? ?? const [])
            if (item is Map<String, dynamic>) TimelineLesson.fromJson(item),
        ]..sort((a, b) => a.startTime.compareTo(b.startTime)),
      );
}

/// The branch's rooms on one day and its figures.
class ClassroomTimeline {
  const ClassroomTimeline({
    required this.classrooms,
    this.lessons = 0,
    this.totalClassrooms = 0,
    this.freeNow = 0,
    this.activeGroups = 0,
    this.conflicts = 0,
    this.occupancyPercent = 0,
  });

  final int lessons;
  final int totalClassrooms;
  final int freeNow;
  final int activeGroups;
  final int conflicts;
  final num occupancyPercent;
  final List<TimelineClassroom> classrooms;

  /// Reads `data` of the answer.
  factory ClassroomTimeline.fromJson(Map<String, dynamic> data) {
    final stats = jsonObject(data['stats']) ?? const {};
    return ClassroomTimeline(
      lessons: looseInt(stats['lessonsToday']) ?? 0,
      totalClassrooms: looseInt(stats['totalClassrooms']) ?? 0,
      freeNow: looseInt(stats['freeClassroomsNow']) ?? 0,
      activeGroups: looseInt(stats['activeGroups']) ?? 0,
      conflicts: looseInt(stats['conflictGroupsCount']) ?? 0,
      occupancyPercent: looseNum(stats['occupancyPercent']) ?? 0,
      classrooms: [
        for (final item in data['classrooms'] as List? ?? const [])
          if (item is Map<String, dynamic>) TimelineClassroom.fromJson(item),
      ],
    );
  }
}
