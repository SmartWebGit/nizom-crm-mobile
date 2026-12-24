import 'package:nizom_crm_mobile/core/enums/timesheet_day_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A day off of the branch: nobody is expected at work, and the salary does not shrink.
class TimesheetHoliday {
  const TimesheetHoliday({
    required this.id,
    required this.date,
    required this.name,
  });

  factory TimesheetHoliday.fromJson(Map<String, dynamic> json) =>
      TimesheetHoliday(
        id: looseInt(json['id']) ?? 0,
        date: parseDate(json['date']) ?? DateTime(2000),
        name: trimmedString(json['name']),
      );

  final int id;
  final DateTime date;
  final String name;
}

/// What a day of a person's month was, for the calendar and its legend (the web's `getCellKind`).
enum TimesheetDayKind {
  /// A working day of the schedule, worked.
  worked,

  /// Worked on a day off or a holiday.
  extra,

  /// A working day of the schedule that was missed; the reason says why.
  absent,
  holiday,

  /// A day off by the schedule.
  off,

  /// A mentor's day with a held lesson.
  lessonHeld,

  /// A mentor's past day where no lesson is marked as held: it is not paid for.
  lessonUnmarked,

  /// A mentor's lessons of today or later that nobody could mark yet.
  lessonAhead,
}

/// One day of a person in the timesheet.
class TimesheetDay {
  const TimesheetDay({
    required this.date,
    required this.isHoliday,
    required this.isPlanned,
    required this.isWorked,
    required this.hours,
    required this.reason,
    required this.isException,
    required this.comment,
  });

  factory TimesheetDay.fromJson(Map<String, dynamic> json) => TimesheetDay(
    date: parseDate(json['date']) ?? DateTime(2000),
    isHoliday: json['isHoliday'] == true,
    isPlanned: json['isPlanned'] == true,
    isWorked: json['isWorked'] == true,
    hours: looseNum(json['hours']) ?? 0,
    reason: TimesheetAbsenceReason.fromValue(json['reason']),
    isException: json['isException'] == true,
    comment: nonEmptyString(json['comment']),
  );

  final DateTime date;
  final bool isHoliday;

  /// A working day by the schedule (a holiday is not one).
  final bool isPlanned;
  final bool isWorked;
  final num hours;
  final TimesheetAbsenceReason? reason;

  /// A manual mark stands on this day: it can be taken off.
  final bool isException;
  final String? comment;
}

/// An employee or a teacher in the month's timesheet.
class TimesheetPerson {
  const TimesheetPerson({
    required this.isMentor,
    required this.employeeUserId,
    required this.mentorId,
    required this.fullName,
    required this.roleName,
    required this.isReadOnly,
    required this.isPayrollLocked,
    required this.hasSchedule,
    required this.workDays,
    required this.hoursPerDay,
    required this.plannedDays,
    required this.workedDays,
    required this.plannedHours,
    required this.workedHours,
    required this.days,
  });

  factory TimesheetPerson.fromJson(Map<String, dynamic> json) {
    final days = json['days'];
    return TimesheetPerson(
      isMentor: json['kind'] == 'Mentor',
      employeeUserId: looseInt(json['employeeUserId']),
      mentorId: looseInt(json['mentorId']),
      fullName: trimmedString(json['fullName']),
      roleName: nonEmptyString(json['role']),
      isReadOnly: json['isReadOnly'] == true,
      isPayrollLocked: json['isPayrollLocked'] == true,
      hasSchedule: json['hasSchedule'] == true,
      workDays: Weekday.parseList(nonEmptyString(json['workDays'])),
      hoursPerDay: looseNum(json['hoursPerDay']),
      plannedDays: looseInt(json['plannedDays']) ?? 0,
      workedDays: looseInt(json['workedDays']) ?? 0,
      plannedHours: looseNum(json['plannedHours']) ?? 0,
      workedHours: looseNum(json['workedHours']) ?? 0,
      days: [
        if (days is List)
          for (final item in days)
            if (item is Map<String, dynamic>) TimesheetDay.fromJson(item),
      ],
    );
  }

  final bool isMentor;
  final int? employeeUserId;
  final int? mentorId;
  final String fullName;

  /// The role as the server names it (`Admin`, `Manager`, `User`); a teacher has none.
  final String? roleName;

  /// A teacher's timesheet follows the journal and cannot be marked here.
  final bool isReadOnly;

  /// The person's salary of the month is approved or paid: no more changes.
  final bool isPayrollLocked;
  final bool hasSchedule;

  /// Weekdays of the schedule.
  final Set<Weekday> workDays;
  final num? hoursPerDay;
  final int plannedDays;
  final int workedDays;
  final num plannedHours;
  final num workedHours;
  final List<TimesheetDay> days;

  /// The person in the route: `employee` or `mentor`, then the id.
  int get id => (isMentor ? mentorId : employeeUserId) ?? 0;

  /// The days with a manual mark. A mentor has none: their days come from the journal.
  List<TimesheetDay> get marks => [
    for (final day in days)
      if (day.isException) day,
  ];

  /// What [day] was. The server says "not worked" of a mentor's lessons that are still ahead too, so
  /// today and later are told apart here.
  TimesheetDayKind kindOf(TimesheetDay day) {
    if (isMentor) {
      if (day.isWorked) return TimesheetDayKind.lessonHeld;
      return isBeforeDushanbeToday(day.date)
          ? TimesheetDayKind.lessonUnmarked
          : TimesheetDayKind.lessonAhead;
    }
    if (day.isWorked) {
      return day.isPlanned ? TimesheetDayKind.worked : TimesheetDayKind.extra;
    }
    if (day.isHoliday) return TimesheetDayKind.holiday;
    return day.isPlanned ? TimesheetDayKind.absent : TimesheetDayKind.off;
  }

  /// The mark of [day] names hours other than those of the schedule.
  bool hasOwnHours(TimesheetDay day) =>
      day.isException &&
      day.isWorked &&
      day.hours > 0 &&
      day.hours != hoursPerDay;

  /// A mentor's past days without a held lesson.
  int get unmarkedDays => days
      .where((day) => kindOf(day) == TimesheetDayKind.lessonUnmarked)
      .length;

  /// Fewer days than planned. A mentor's lessons that are still ahead are not a shortfall.
  bool get isShort => isMentor ? unmarkedDays > 0 : workedDays < plannedDays;
}

/// The branch's timesheet of one month (`GET /api/Timesheet`).
class TimesheetMonth {
  const TimesheetMonth({
    required this.year,
    required this.month,
    required this.isConfirmed,
    required this.confirmedByName,
    required this.confirmedAt,
    required this.holidays,
    required this.people,
  });

  factory TimesheetMonth.fromJson(Map<String, dynamic> json) {
    final holidays = json['holidays'];
    final people = json['people'];
    return TimesheetMonth(
      year: looseInt(json['year']) ?? 0,
      month: looseInt(json['month']) ?? 0,
      isConfirmed: json['isConfirmed'] == true,
      confirmedByName: nonEmptyString(json['confirmedByName']),
      confirmedAt: parseDate(json['confirmedAt']),
      holidays: [
        if (holidays is List)
          for (final item in holidays)
            if (item is Map<String, dynamic>) TimesheetHoliday.fromJson(item),
      ],
      people: [
        if (people is List)
          for (final item in people)
            if (item is Map<String, dynamic>) TimesheetPerson.fromJson(item),
      ],
    );
  }

  final int year;
  final int month;

  /// The month is checked: everything is read-only until the mark is taken off.
  final bool isConfirmed;
  final String? confirmedByName;
  final DateTime? confirmedAt;
  final List<TimesheetHoliday> holidays;
  final List<TimesheetPerson> people;

  List<TimesheetPerson> get employees => [
    for (final person in people)
      if (!person.isMentor) person,
  ];

  List<TimesheetPerson> get mentors => [
    for (final person in people)
      if (person.isMentor) person,
  ];

  /// The person of a route (`mentor` or `employee`) with [id], if the month has them.
  TimesheetPerson? person({required bool mentor, required int id}) {
    for (final person in people) {
      if (person.isMentor == mentor && person.id == id) return person;
    }
    return null;
  }
}
