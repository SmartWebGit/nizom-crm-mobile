import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A classroom of the branch (`GetClassroomDto`, `nizom-docs/api/classrooms-schedule.md`): its
/// name, what is in it, how many it seats, and whether a new group may take it.
class Classroom {
  const Classroom({
    required this.id,
    required this.name,
    required this.isActive,
    this.description,
    this.capacity,
    this.centerId,
    this.centerName,
  });

  factory Classroom.fromJson(Map<String, dynamic> json) => Classroom(
    id: looseInt(json['id']) ?? 0,
    name: trimmedString(json['name']),
    isActive: json['isActive'] != false,
    description: nonEmptyString(json['description']),
    capacity: looseInt(json['capacity']),
    centerId: looseInt(json['centerId']),
    centerName: nonEmptyString(jsonObject(json['center'])?['name']),
  );

  final int id;
  final String name;

  /// `false`: not offered for a new group, not in the day's timeline.
  final bool isActive;
  final String? description;

  /// Seats, 1 to 200; `null` when not set.
  final int? capacity;
  final int? centerId;
  final String? centerName;
}
