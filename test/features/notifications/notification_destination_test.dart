import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_destination.dart';

AppNotification _notice(String type, Map<String, dynamic>? data) =>
    AppNotification.fromJson({
      'id': 1,
      'type': type,
      'title': 'Title',
      'body': 'Body',
      'data': data,
    });

void main() {
  test('a lesson opens the journal of its group, also a cluster subject', () {
    final plain = _notice(NotificationTypes.lessonCancelled, {
      'entityType': 'Lesson',
      'entityId': 9031,
      'extra': {'groupId': '12', 'date': '2026-12-12'},
    });
    final subject = _notice(NotificationTypes.substitutionAssigned, {
      'entityType': 'Lesson',
      'entityId': 9032,
      'extra': {'groupId': '14', 'clusterGroupId': '3', 'date': '2026-12-12'},
    });
    expect(notificationLocation(plain), '/groups/12/journal');
    expect(notificationLocation(subject), '/groups/14/journal');
  });

  test('a lesson without its group leads nowhere', () {
    final notice = _notice(NotificationTypes.lessonCancelled, {
      'entityType': 'Lesson',
      'entityId': 9031,
    });
    expect(notificationLocation(notice), isNull);
  });

  test('group, cluster cohort and payroll record open their screens', () {
    expect(
      notificationLocation(
        _notice('GroupScheduleChanged', {'entityType': 'Group', 'entityId': 7}),
      ),
      '/groups/7',
    );
    expect(
      notificationLocation(
        _notice('GroupStudentsAdded', {
          'entityType': 'ClusterGroup',
          'entityId': 4,
        }),
      ),
      '/cluster-groups/4',
    );
    expect(
      notificationLocation(
        _notice('PayrollBonusAdded', {
          'entityType': 'PayrollRecord',
          'entityId': 55,
          'extra': {'adjustmentId': '9'},
        }),
      ),
      '/my-salary/55',
    );
  });

  test('a transfer between cluster cohorts opens the target cohort', () {
    final notice = _notice(NotificationTypes.transferredIn, {
      'entityType': 'Student',
      'entityId': 5,
      'extra': {'sourceClusterGroupId': '1', 'targetClusterGroupId': '2'},
    });
    expect(notificationLocation(notice), '/cluster-groups/2');
  });

  test('"left your group", a task, unknown or no link lead nowhere', () {
    expect(
      notificationLocation(
        _notice(NotificationTypes.transferredOut, {
          'entityType': 'Student',
          'entityId': 5,
          'extra': {'targetGroupId': '2'},
        }),
      ),
      isNull,
    );
    expect(
      notificationLocation(
        _notice('TaskAssigned', {'entityType': 'Task', 'entityId': 3}),
      ),
      isNull,
    );
    expect(notificationLocation(_notice('Whatever', null)), isNull);
  });
}
