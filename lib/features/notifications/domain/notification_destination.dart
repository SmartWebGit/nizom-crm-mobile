import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';

/// The screen a notification opens for [role], or `null` when it leads nowhere in the app (yet). One
/// rule for both a tap in the bell and a tap on a push (`nizom-docs/api/notifications.md`, `data`).
/// A screen the role may not open is no link at all, as on the web: the tap only marks it read.
String? notificationLocation(AppNotification notification, Role? role) {
  if (role == null) return null;
  final location = role == Role.student
      ? _studentLocation(notification) ?? _location(notification, role)
      : _location(notification, role);
  if (location == null || !canAccessPath(role, location)) return null;
  return location;
}

/// The student's own kinds: they open the student's screens, whatever their link.
String? _studentLocation(AppNotification notification) {
  final type = notification.type;
  // A money notice: the wallet says what came in or went out and what is left to pay.
  if (NotificationTypes.studentMoney.contains(type)) {
    return AppRoutes.studentWallet;
  }
  if (NotificationTypes.studentLessons.contains(type)) {
    return AppRoutes.studentSchedule;
  }
  final link = notification.link;
  // A missed lesson or the lesson's marks: "My lessons" of its group (a cluster subject's own
  // group) shows the mark; without the group, "Homework" on the home does.
  if (NotificationTypes.studentMarks.contains(type)) {
    return _group(link?.extraId('groupId')) ?? AppRoutes.home;
  }
  // A cohort of a cluster has no screen of the student's: its subjects are under "Groups".
  if (NotificationTypes.studentGroups.contains(type)) {
    final group = link?.entityType == 'Group' ? _group(link?.entityId) : null;
    return group ?? AppRoutes.groups;
  }
  return null;
}

String? _location(AppNotification notification, Role role) {
  final link = notification.link;
  // Kinds about a whole list, not one record: their link says nothing about where to go.
  switch (notification.type) {
    case NotificationTypes.smsBalanceLow:
      return AppRoutes.smsBalance;
    case NotificationTypes.unmarkedDigest || NotificationTypes.unmarkedReminder:
      // The mentor's own unmarked lessons are on "Today".
      return role == Role.mentor ? AppRoutes.home : AppRoutes.unmarkedLessons;
    case NotificationTypes.printFailed:
      // The receipt of a wallet operation is on the student's card, any other is an expense's.
      return switch ((
        link?.extraId('studentId'),
        link?.extraId('transactionId'),
      )) {
        (final studentId?, _) => AppRoutes.studentCard(studentId),
        (null, _?) => AppRoutes.financeExpenses,
        _ => null,
      };
  }
  if (link == null) return null;
  final id = link.entityId;
  return switch (link.entityType) {
    // A subject of a cluster is an ordinary group: its journal is the group's journal.
    'Lesson' => _groupJournal(link.extraId('groupId')),
    'Group' => _group(id),
    'ClusterGroup' => id == null ? null : AppRoutes.clusterGroup(id),
    'Student' => _transferTarget(notification.type, link),
    'PayrollRecord' => _payroll(notification.type, id, role),
    'Task' => id == null ? null : AppRoutes.task(id),
    'ReceiptComplaint' => AppRoutes.complaints,
    // The branch's receipt printer is silent: its state is on the list of printers.
    'ReceiptAgent' => AppRoutes.printers,
    'Candidate' => AppRoutes.candidates,
    // The refund or the cancellation itself is the news: "Cancellations and refunds" of its day.
    'AccountLog' => _cashDay(notification.createdAt, tab: 'corrections'),
    'DailyDigest' => _cashDay(_dayOfDigest(id)),
    // A lesson plan the manager sent back: it is opened from its group.
    'GroupLessonPlan' => _group(link.extraId('groupId')),
    _ => null,
  };
}

/// "Came in" and "moved between your groups" open the group the student is in now; "left your
/// group" has nowhere to go.
String? _transferTarget(String type, NotificationLink link) {
  if (type == NotificationTypes.transferredOut) return null;
  final cluster = link.extraId('targetClusterGroupId');
  if (cluster != null) return AppRoutes.clusterGroup(cluster);
  return _group(link.extraId('targetGroupId'));
}

/// The server gives a payslip only for an approved or paid record. A bonus, fine or advance
/// usually lands on a month still being calculated, so those open the salary list instead. Whoever
/// counts the salaries gets the record itself.
String? _payroll(String type, int? id, Role role) {
  if (role != Role.mentor) {
    return id == null ? AppRoutes.salary : AppRoutes.salaryRecord(id);
  }
  final payslip =
      type == NotificationTypes.payrollApproved ||
      type == NotificationTypes.payrollPaid;
  if (payslip && id != null) return '${AppRoutes.mySalary}/$id';
  return AppRoutes.mySalary;
}

String? _group(int? id) => id == null ? null : '${AppRoutes.groups}/$id';

String? _groupJournal(int? id) =>
    id == null ? null : AppRoutes.groupJournal(id);

/// The cash control of one [day] (the screen reads `from`, `to` and `tab`, like the web's); of this
/// month when the day is unknown.
String _cashDay(DateTime? day, {String? tab}) {
  final date = day == null ? null : formatApiDate(day);
  final query = {'tab': ?tab, 'from': ?date, 'to': ?date};
  return query.isEmpty
      ? AppRoutes.cashControl
      : Uri(path: AppRoutes.cashControl, queryParameters: query).toString();
}

/// `20261205` → that day.
DateTime? _dayOfDigest(int? id) {
  if (id == null) return null;
  final day = DateTime(id ~/ 10000, id ~/ 100 % 100, id % 100);
  return day.year < 2000 || day.year > 2100 ? null : day;
}
