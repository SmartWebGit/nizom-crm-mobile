import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// A new subgroup of a cluster group: one subject with its teacher, classroom, time and the dates
/// of its lessons. New subgroups always go by picked dates (the web's `createSubgroupSchema`).
/// Sent in `POST /api/ClusterGroup` (inside `subgroups[i]`) and `POST .../{id}/subgroups`.
class SubgroupDraft {
  const SubgroupDraft({
    required this.subjectId,
    required this.subjectName,
    this.mentorId,
    this.classroomId,
    this.start,
    this.end,
    this.dates = const {},
  });

  final int subjectId;
  final String subjectName;
  final int? mentorId;
  final int? classroomId;
  final TimeOfDay? start;
  final TimeOfDay? end;

  /// Calendar days, no time.
  final Set<DateTime> dates;

  /// Everything the server needs is there and the lesson ends after it starts.
  bool get isComplete {
    final from = start;
    final to = end;
    return mentorId != null &&
        from != null &&
        to != null &&
        to.hour * 60 + to.minute > from.hour * 60 + from.minute &&
        dates.isNotEmpty;
  }

  /// The dates in calendar order.
  List<DateTime> get sortedDates => dates.toList()..sort();

  /// The form-data fields, each name after [prefix] (`subgroups[0].` inside a new cluster group,
  /// nothing for a subgroup on its own).
  List<MapEntry<String, String>> toFields([String prefix = '']) => [
    MapEntry('${prefix}subjectId', '$subjectId'),
    MapEntry('${prefix}mentorId', '$mentorId'),
    if (classroomId != null) MapEntry('${prefix}classroomId', '$classroomId'),
    MapEntry('${prefix}lessonStartTime', formatTime(start)),
    MapEntry('${prefix}lessonEndTime', formatTime(end)),
    for (final (index, day) in sortedDates.indexed)
      MapEntry('${prefix}dates[$index]', formatApiDate(day)),
  ];
}
