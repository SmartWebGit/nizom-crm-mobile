import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A stretch of a classroom's day, free or taken (`availableTimeSlots` of
/// `GET /api/Classroom/{id}/schedule`): from 08:00 to 22:00, free and taken in turn.
class ClassroomSlot {
  const ClassroomSlot({
    required this.start,
    required this.end,
    required this.isAvailable,
    this.occupiedBy,
  });

  factory ClassroomSlot.fromJson(Map<String, dynamic> json) => ClassroomSlot(
    start: shortTime(json['startTime']),
    end: shortTime(json['endTime']),
    isAvailable: json['isAvailable'] == true,
    occupiedBy: nonEmptyString(json['occupiedBy']),
  );

  /// `09:00`.
  final String start;
  final String end;
  final bool isAvailable;

  /// The group in the room; `null` when free.
  final String? occupiedBy;
}
