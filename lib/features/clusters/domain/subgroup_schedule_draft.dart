import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_plan.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';

/// What is filled in the schedule form of a subgroup: lessons on days of the week inside a term, or
/// on picked dates (`nizom-docs/api/clusters.md` §3, §13).
class SubgroupScheduleDraft {
  const SubgroupScheduleDraft({
    required this.saved,
    required this.byDates,
    this.days = const {},
    this.start,
    this.end,
    this.from,
    this.to,
    this.lessons = const LessonDatesPick(),
    this.startNewBlock = false,
  });

  /// The form as it opens on the [saved] schedule. A term that is over is offered to the end of
  /// the cluster group ([cohortEnd]); a subgroup by dates that is switched to days of the week
  /// starts tomorrow.
  factory SubgroupScheduleDraft.of(
    SubgroupSchedule saved, {
    DateTime? cohortStart,
    DateTime? cohortEnd,
  }) {
    final tomorrow = _tomorrow();
    final first = parseDay(cohortStart);
    final last = parseDay(cohortEnd);
    final from = !saved.byDates && saved.startDate != null
        ? saved.startDate
        : first != null && first.isAfter(tomorrow)
        ? first
        : tomorrow;
    final keepsEnd =
        !saved.byDates &&
        saved.endDate != null &&
        !isBeforeDushanbeToday(saved.endDate);
    final to = keepsEnd
        ? saved.endDate
        : last != null && last.isAfter(tomorrow)
        ? last
        : null;
    final dates = {
      for (final day in saved.lessonDates)
        if (!day.isBefore(tomorrow)) day,
    };
    return SubgroupScheduleDraft(
      saved: saved,
      byDates: saved.byDates,
      days: saved.lessonDays,
      start: parseTime(saved.lessonStartTime),
      end: parseTime(saved.lessonEndTime),
      from: from,
      to: to,
      lessons: LessonDatesPick(
        dates: dates,
        // Somebody who left the team would be put back into it by being named here.
        mentorByDate: {
          for (final day in dates)
            if (saved.mentorByDate[day] case final mentorId?
                when saved.mentors.any((mentor) => mentor.id == mentorId))
              day: mentorId,
        },
      ),
    );
  }

  final SubgroupSchedule saved;
  final bool byDates;
  final Set<Weekday> days;
  final TimeOfDay? start;
  final TimeOfDay? end;

  /// The term, for days of the week.
  final DateTime? from;
  final DateTime? to;

  /// The picked days, for lessons by dates.
  final LessonDatesPick lessons;
  final bool startNewBlock;

  static DateTime _tomorrow() {
    final today = parseDate(dushanbeToday())!;
    return DateTime(today.year, today.month, today.day + 1);
  }

  /// Saving turns the subgroup from days of the week to dates, or the other way round.
  bool get switchesMode => byDates != saved.byDates;

  bool get timeIsValid {
    final from = start;
    final to = end;
    return from != null &&
        to != null &&
        to.hour * 60 + to.minute > from.hour * 60 + from.minute;
  }

  bool get termIsValid {
    final first = from;
    final last = to;
    return first != null && last != null && last.isAfter(first);
  }

  bool get isComplete =>
      timeIsValid &&
      (byDates ? lessons.dates.isNotEmpty : days.isNotEmpty && termIsValid);

  /// An end of the term was moved to a day before today: only a manager may, with a reason (§13.4).
  /// The term sent back as it was does not count.
  bool get changesPast =>
      !byDates &&
      (_movedToPast(from, saved.startDate) || _movedToPast(to, saved.endDate));

  static bool _movedToPast(DateTime? day, DateTime? before) =>
      day != null && day != before && isBeforeDushanbeToday(day);

  /// Whether to ask "does a new block begin": the current block still has a picked lesson ahead and
  /// a day after its end was added (§3.1). Otherwise the server places the new dates by itself.
  bool get asksNewBlock {
    final block = saved.currentBlock;
    final blockEnd = block?.to;
    if (!byDates || block == null || blockEnd == null) return false;
    final before = saved.lessonDates.toSet();
    return lessons.dates.any((day) => !day.isAfter(blockEnd)) &&
        lessons.dates.any(
          (day) => day.isAfter(blockEnd) && !before.contains(day),
        );
  }

  /// What is filled in, item by item: equal lists mean the form is as it was.
  List<Object?> get values => [
    byDates,
    [for (final day in Weekday.values) days.contains(day)].join(),
    start,
    end,
    from,
    to,
    [for (final day in lessons.sorted) '$day ${lessons.mentorByDate[day]}']
        .join(),
    startNewBlock,
  ];

  SubgroupDatesPlan get datesPlan => SubgroupDatesPlan(
    lessons: lessons,
    start: start!,
    end: end!,
    savedMentors: saved.mentorByDate,
    startNewBlock: asksNewBlock && startNewBlock,
  );

  SubgroupWeekPlan weekPlan({String? reason}) => SubgroupWeekPlan(
    days: days,
    start: start!,
    end: end!,
    from: from!,
    to: to!,
    reason: reason,
  );

  SubgroupScheduleDraft copyWith({
    bool? byDates,
    Set<Weekday>? days,
    TimeOfDay? start,
    TimeOfDay? end,
    DateTime? from,
    DateTime? to,
    LessonDatesPick? lessons,
    bool? startNewBlock,
  }) => SubgroupScheduleDraft(
    saved: saved,
    byDates: byDates ?? this.byDates,
    days: days ?? this.days,
    start: start ?? this.start,
    end: end ?? this.end,
    from: from ?? this.from,
    to: to ?? this.to,
    lessons: lessons ?? this.lessons,
    startNewBlock: startNewBlock ?? this.startNewBlock,
  );
}
