import 'package:nizom_crm_mobile/core/enums/timesheet_day_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// What the form of marked days sends (`PUT /api/Timesheet/days`). [status] `null` takes the marks
/// off and returns the days to the schedule.
class TimesheetMarkForm {
  const TimesheetMarkForm({
    required this.employeeUserId,
    required this.dates,
    required this.status,
    this.reason,
    this.hours,
    this.comment = '',
  });

  final int employeeUserId;
  final List<DateTime> dates;
  final TimesheetDayStatus? status;
  final TimesheetAbsenceReason? reason;
  final num? hours;
  final String comment;

  Map<String, Object?> toJson() => {
    'employeeUserId': employeeUserId,
    'dates': [for (final date in dates) formatApiDate(date)],
    'status': status?.value,
    if (status == TimesheetDayStatus.absent && reason != null)
      'reason': reason!.value,
    if (status == TimesheetDayStatus.worked && hours != null) 'hours': hours,
    if (comment.trim().isNotEmpty) 'comment': comment.trim(),
  };
}

/// What the form of a schedule sends (`PUT /api/Timesheet/schedule/{id}`).
class TimesheetScheduleForm {
  const TimesheetScheduleForm({
    required this.workDays,
    required this.hoursPerDay,
    required this.effectiveFrom,
  });

  final Set<Weekday> workDays;
  final num hoursPerDay;
  final DateTime effectiveFrom;

  Map<String, Object?> toJson() => {
    'workDays': ([for (final day in workDays) day.number]..sort()).join(','),
    'hoursPerDay': hoursPerDay,
    'effectiveFrom': formatApiDate(effectiveFrom),
  };
}

/// What the forms check before sending.
abstract final class TimesheetRules {
  /// The server takes 1–62 dates at once.
  static const maxDates = 62;
  static const commentMax = 500;
  static const hoursMin = 0.5;
  static const hoursMax = 24;

  /// Every day from [from] to [to], both included; empty when [to] is before [from].
  static List<DateTime> range(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return [
      for (
        var day = start;
        !day.isAfter(end);
        day = DateTime(day.year, day.month, day.day + 1)
      )
        day,
    ];
  }

  /// A number of hours with a dot or a comma; `null` for a blank or an unreadable text.
  static num? parseHours(String raw) {
    final text = raw.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    return num.tryParse(text);
  }

  static bool validWorkedHours(String raw) {
    if (raw.trim().isEmpty) return true;
    final hours = parseHours(raw);
    return hours != null && hours >= 0 && hours <= hoursMax;
  }

  static bool validScheduleHours(String raw) {
    final hours = parseHours(raw);
    return hours != null && hours >= hoursMin && hours <= hoursMax;
  }
}
