import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';

/// The screen a notification opens, or `null` when it leads nowhere in the app (yet). One rule for
/// both a tap in the bell and a tap on a push (`nizom-docs/api/notifications.md`, `data`).
/// The router still checks the role: a screen the person may not open sends them home.
String? notificationLocation(AppNotification notification) {
  // A student's money notice: the wallet says what came in or went out and what is left to pay.
  if (NotificationTypes.studentMoney.contains(notification.type)) {
    return AppRoutes.studentWallet;
  }
  if (NotificationTypes.studentLessons.contains(notification.type)) {
    return AppRoutes.studentSchedule;
  }
  final link = notification.link;
  // A missed lesson or the lesson's marks: "My lessons" of its group (a cluster subject's own
  // group) shows the mark; without the group, "Homework" on the home does.
  if (NotificationTypes.studentMarks.contains(notification.type)) {
    return _group(link?.extraId('groupId')) ?? AppRoutes.home;
  }
  // A cohort of a cluster has no screen of the student's: its subjects are under "Groups".
  if (NotificationTypes.studentGroups.contains(notification.type)) {
    final group = link?.entityType == 'Group' ? _group(link?.entityId) : null;
    return group ?? AppRoutes.groups;
  }
  if (link == null) return null;
  final id = link.entityId;
  return switch (link.entityType) {
    // A subject of a cluster is an ordinary group: its journal is the group's journal.
    'Lesson' => _groupJournal(link.extraId('groupId')),
    'Group' => _group(id),
    'ClusterGroup' => id == null ? null : AppRoutes.clusterGroup(id),
    'Student' => _transferTarget(notification.type, link),
    'PayrollRecord' => _payroll(notification.type, id),
    'Task' => id == null ? null : AppRoutes.task(id),
    'ReceiptComplaint' => AppRoutes.complaints,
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
/// usually lands on a month still being calculated, so those open the salary list instead.
String? _payroll(String type, int? id) {
  final payslip =
      type == NotificationTypes.payrollApproved ||
      type == NotificationTypes.payrollPaid;
  if (payslip && id != null) return '${AppRoutes.mySalary}/$id';
  return AppRoutes.mySalary;
}

String? _group(int? id) => id == null ? null : '${AppRoutes.groups}/$id';

String? _groupJournal(int? id) =>
    id == null ? null : AppRoutes.groupJournal(id);
