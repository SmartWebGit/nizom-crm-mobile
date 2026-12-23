import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_plan.dart';

/// The lesson days one mentor got.
typedef MentorDates = ({int mentorId, String name, List<DateTime> dates});

/// What came of saving a subgroup's lesson dates: who teaches on which day and what the server left
/// as it was (the answer of `PUT .../lesson-dates`, `nizom-docs/api/clusters.md` §3).
class LessonDatesResult {
  const LessonDatesResult({
    this.byMentor = const [],
    this.autoCount = 0,
    this.keptCount = 0,
    this.overlapCount = 0,
  });

  /// Reads the answer [json] to [plan]: the days the plan gave to nobody were shared out by the
  /// server.
  factory LessonDatesResult.of(
    SubgroupDatesPlan plan,
    Map<String, dynamic> json,
  ) {
    final byMentor = <int, MentorDates>{};
    var auto = 0;
    for (final item in _objects(json['lessonMentors'])) {
      final date = parseDay(item['date']);
      final mentorId = looseInt(item['mentorId']);
      if (date == null || mentorId == null) continue;
      if (!plan.lessons.mentorByDate.containsKey(date)) auto++;
      byMentor
          .putIfAbsent(
            mentorId,
            () => (
              mentorId: mentorId,
              name: trimmedString(item['mentorName']),
              dates: [],
            ),
          )
          .dates
          .add(date);
    }
    for (final mentor in byMentor.values) {
      mentor.dates.sort();
    }
    return LessonDatesResult(
      byMentor: byMentor.values.toList(),
      autoCount: auto,
      keptCount: _count(json['keptDatesWithData']),
      overlapCount: _count(json['mentorConflicts']),
    );
  }

  static Iterable<Map<String, dynamic>> _objects(Object? value) =>
      value is List ? value.whereType<Map<String, dynamic>>() : const [];

  static int _count(Object? value) => value is List ? value.length : 0;

  final List<MentorDates> byMentor;

  /// Days sent without a mentor: the server picked who teaches.
  final int autoCount;

  /// Days taken off the plan that already have marks, so their lessons stay.
  final int keptCount;

  /// Lessons saved although the mentor teaches elsewhere at that time.
  final int overlapCount;

  /// There is something the form did not show: the days were shared out, or some stayed.
  bool get hasNews => (byMentor.length > 1 && autoCount > 0) || keptCount > 0;
}
