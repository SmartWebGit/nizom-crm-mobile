import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

/// When a group meets, seen from [clock] (Dushanbe wall clock): is a lesson going on, which day is
/// next. Used by the group card and by the "by next lesson" order of the list.
class GroupSchedule {
  GroupSchedule(this.group, this.clock);

  final Group group;
  final DateTime clock;

  static const int _minutesInDay = 24 * 60;

  static int? _minutes(String time) {
    final parsed = parseTime(time);
    return parsed == null ? null : parsed.hour * 60 + parsed.minute;
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Weekday _dayAfter(int shift) {
    final number = (clock.weekday - 1 + shift) % 7 + 1;
    return Weekday.values.firstWhere((day) => day.number == number);
  }

  bool get _withinTerm {
    final today = _dayOnly(clock);
    final start = group.startDate;
    if (start != null && today.isBefore(_dayOnly(start))) return false;
    final end = group.endDate;
    if (end != null && today.isAfter(_dayOnly(end))) return false;
    return true;
  }

  bool get isNow {
    if (group.status == GroupStatus.inactive ||
        group.status == GroupStatus.completed) {
      return false;
    }
    if (!_withinTerm) return false;
    if (!group.lessonDays.contains(_dayAfter(0))) return false;
    final start = _minutes(group.lessonStartTime);
    final end = _minutes(group.lessonEndTime);
    if (start == null || end == null) return false;
    final now = clock.hour * 60 + clock.minute;
    return now >= start && now < end;
  }

  /// Today if it is a lesson day whose lesson has not ended yet, else the next lesson day.
  Weekday? get nextDay {
    final end = _minutes(group.lessonEndTime);
    final now = clock.hour * 60 + clock.minute;
    final endedToday = end != null && now >= end;
    for (var shift = endedToday ? 1 : 0; shift <= 7; shift++) {
      final day = _dayAfter(shift);
      if (group.lessonDays.contains(day)) return day;
    }
    return null;
  }

  /// Minutes until the next lesson starts; a lesson going on is `0`. A group without a schedule
  /// goes last.
  int get minutesToNext {
    if (isNow) return 0;
    final start = _minutes(group.lessonStartTime) ?? 0;
    final now = clock.hour * 60 + clock.minute;
    for (var shift = 0; shift <= 7; shift++) {
      if (!group.lessonDays.contains(_dayAfter(shift))) continue;
      final wait = shift * _minutesInDay + start - now;
      if (wait >= 0) return wait;
    }
    return 8 * _minutesInDay;
  }
}
