import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A lesson of a subgroup that has been, today's included, with who taught it. The name stays after
/// the mentor was replaced or left (`SubgroupLessonHistoryItemDto`, `nizom-docs/api/clusters.md`
/// §11.1).
class SubgroupLesson {
  const SubgroupLesson({
    required this.lessonId,
    required this.date,
    required this.mentorName,
    required this.mentorInTeam,
    required this.held,
  });

  factory SubgroupLesson.fromJson(Map<String, dynamic> json) => SubgroupLesson(
    lessonId: looseInt(json['lessonId']) ?? 0,
    date: parseDate(json['date']),
    mentorName: nonEmptyString(json['mentorName']),
    mentorInTeam: json['mentorInCurrentTeam'] == true,
    held: json['isHeld'] == true,
  );

  final int lessonId;
  final DateTime? date;

  /// `null` in old data without a mentor on the lesson.
  final String? mentorName;

  /// `false`: they were taken out of the team or taught as a substitute.
  final bool mentorInTeam;
  final bool held;
}
