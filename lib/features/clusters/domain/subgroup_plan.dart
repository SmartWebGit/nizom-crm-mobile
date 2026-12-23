import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';

/// A subgroup's lessons on picked dates: the body of `PUT .../lesson-dates`
/// (`nizom-docs/api/clusters.md` §3, §3.1).
class SubgroupDatesPlan {
  const SubgroupDatesPlan({
    required this.lessons,
    required this.start,
    required this.end,
    this.savedMentors = const {},
    this.startNewBlock = false,
  });

  final LessonDatesPick lessons;

  /// Who teaches on the days that are already saved. The server keeps them, so only what differs
  /// goes out: a mentor whose contract is over is refused when named again.
  final Map<DateTime, int> savedMentors;
  final TimeOfDay start;
  final TimeOfDay end;

  /// The dates after the current block open the next one.
  final bool startNewBlock;

  Map<String, dynamic> toJson() {
    final mentors = {
      for (final entry in lessons.mentorByDate.entries)
        if (savedMentors[entry.key] != entry.value) entry.key: entry.value,
    };
    return {
      'dates': [for (final day in lessons.sorted) formatApiDate(day)],
      'lessonStartTime': formatTime(start),
      'lessonEndTime': formatTime(end),
      if (mentors.isNotEmpty)
        'lessonMentors': [
          for (final day in lessons.sorted)
            if (mentors[day] case final mentorId?)
              {'date': formatApiDate(day), 'mentorId': mentorId},
        ],
      if (startNewBlock) 'startNewBlock': true,
    };
  }
}

/// A subgroup's lessons on days of the week inside a term: the body of `PUT .../reschedule`
/// (§13.2).
class SubgroupWeekPlan {
  const SubgroupWeekPlan({
    required this.days,
    required this.start,
    required this.end,
    required this.from,
    required this.to,
    this.reason,
  });

  final Set<Weekday> days;
  final TimeOfDay start;
  final TimeOfDay end;
  final DateTime from;
  final DateTime to;

  /// Why a date in the past was changed; only then (§13.4).
  final String? reason;

  Map<String, dynamic> toJson() => {
    'lessonDays': [
      for (final day in Weekday.values)
        if (days.contains(day)) '${day.number}',
    ].join(','),
    'lessonStartTime': formatTime(start),
    'lessonEndTime': formatTime(end),
    'startDate': formatApiDate(from),
    'endDate': formatApiDate(to),
    'reason': ?reason,
  };
}
