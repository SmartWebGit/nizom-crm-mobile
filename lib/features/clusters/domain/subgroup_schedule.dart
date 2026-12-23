import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/current_lesson_block.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

/// The schedule of one subgroup as its form starts from it: the part of
/// `GET /api/ClusterGroup/{id}/subgroups/{subgroupId}` (`nizom-docs/api/clusters.md` §11, §3.1).
class SubgroupSchedule {
  const SubgroupSchedule({
    this.byDates = false,
    this.lessonDays = const {},
    this.lessonDates = const [],
    this.mentorByDate = const {},
    this.mentors = const [],
    this.lessonStartTime,
    this.lessonEndTime,
    this.startDate,
    this.endDate,
    this.currentBlock,
    this.blockOver = false,
  });

  factory SubgroupSchedule.fromJson(Map<String, dynamic> json) =>
      SubgroupSchedule(
        byDates: json['useExplicitLessonDates'] == true,
        lessonDays: switch (json['lessonDays']) {
          final String days => Weekday.parseList(days),
          _ => const {},
        },
        lessonDates: [
          for (final value in (json['lessonDates'] as List?) ?? const [])
            ?parseDay(value),
        ],
        mentorByDate: {
          for (final item in _objects(json['lessonMentors']))
            if ((parseDay(item['date']), looseInt(item['mentorId'])) case (
              final date?,
              final mentorId?,
            ))
              date: mentorId,
        },
        mentors: [
          for (final item in _objects(json['mentors']))
            GroupMentor.fromJson(item),
        ],
        lessonStartTime: json['lessonStartTime'] as String?,
        lessonEndTime: json['lessonEndTime'] as String?,
        startDate: parseDay(json['startDate']),
        endDate: parseDay(json['endDate']),
        currentBlock: switch (jsonObject(json['currentLessonBlock'])) {
          final block? => CurrentLessonBlock.fromJson(block),
          null => null,
        },
        blockOver:
            json['scheduleExpired'] == true &&
            GroupStatus.fromValue(json['status']) != GroupStatus.inactive,
      );

  static Iterable<Map<String, dynamic>> _objects(Object? value) =>
      value is List ? value.whereType<Map<String, dynamic>>() : const [];

  /// The lessons stand on picked dates, not on days of the week.
  final bool byDates;
  final Set<Weekday> lessonDays;

  /// The picked dates from tomorrow on.
  final List<DateTime> lessonDates;

  /// Who teaches on each of [lessonDates].
  final Map<DateTime, int> mentorByDate;

  /// The whole team, the main one first.
  final List<GroupMentor> mentors;

  /// As the server sends them, `HH:mm:ss`.
  final String? lessonStartTime;
  final String? lessonEndTime;
  final DateTime? startDate;
  final DateTime? endDate;

  /// The block of lessons that is not over yet, if any.
  final CurrentLessonBlock? currentBlock;

  /// The last lesson day has passed and no new ones are set. One that was never started does not
  /// count: its term is only a default (as `ClusterSubgroup.blockOver`).
  final bool blockOver;
}
