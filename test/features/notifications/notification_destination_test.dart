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
        _notice(NotificationTypes.payrollPaid, {
          'entityType': 'PayrollRecord',
          'entityId': 55,
        }),
      ),
      '/my-salary/55',
    );
  });

  test('an approved payslip opens itself, or the list when the id is lost', () {
    expect(
      notificationLocation(
        _notice(NotificationTypes.payrollApproved, {
          'entityType': 'PayrollRecord',
          'entityId': 12,
        }),
      ),
      '/my-salary/12',
    );
    expect(
      notificationLocation(
        _notice(NotificationTypes.payrollApproved, {
          'entityType': 'PayrollRecord',
        }),
      ),
      '/my-salary',
    );
  });

  test('a bonus, fine or advance opens the salary list: no payslip yet', () {
    for (final type in [
      'PayrollBonusAdded',
      'PayrollFineAdded',
      'PayrollAdvanceIssued',
    ]) {
      final notice = _notice(type, {
        'entityType': 'PayrollRecord',
        'entityId': 55,
        'extra': {'adjustmentId': '9'},
      });
      expect(notificationLocation(notice), '/my-salary', reason: type);
    }
  });

  test('a transfer between cluster cohorts opens the target cohort', () {
    final notice = _notice(NotificationTypes.transferredIn, {
      'entityType': 'Student',
      'entityId': 5,
      'extra': {'sourceClusterGroupId': '1', 'targetClusterGroupId': '2'},
    });
    expect(notificationLocation(notice), '/cluster-groups/2');
  });

  test('a task notice opens the task card; without an id it leads nowhere', () {
    expect(
      notificationLocation(
        _notice('TaskAssigned', {'entityType': 'Task', 'entityId': 3}),
      ),
      '/tasks/3',
    );
    expect(
      notificationLocation(_notice('TaskOverdue', {'entityType': 'Task'})),
      isNull,
    );
  });

  test('a new complaint opens the complaints, which wait in "New"', () {
    expect(
      notificationLocation(
        _notice('NewComplaint', {
          'entityType': 'ReceiptComplaint',
          'entityId': 7,
        }),
      ),
      '/complaints',
    );
  });

  test('"left your group", unknown or no link lead nowhere', () {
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
    expect(notificationLocation(_notice('Whatever', null)), isNull);
  });

  test(
    'a student money notice opens the wallet history, whatever its link',
    () {
      expect(
        notificationLocation(
          _notice(NotificationTypes.studentWalletTopUp, {
            'entityType': 'AccountLog',
            'entityId': 905,
          }),
        ),
        '/profile/wallet',
      );
      expect(
        notificationLocation(
          _notice(NotificationTypes.studentInsufficientFunds, {
            'entityType': 'Group',
            'entityId': 12,
          }),
        ),
        '/profile/wallet',
      );
      expect(
        notificationLocation(
          _notice(NotificationTypes.studentWalletCharged, null),
        ),
        '/profile/wallet',
      );
    },
  );

  test("a student's lesson notice opens the student's schedule", () {
    for (final type in NotificationTypes.studentLessons) {
      final notice = _notice(type, {
        'entityType': 'Lesson',
        'entityId': 9031,
        'extra': {'groupId': '12'},
      });
      expect(notificationLocation(notice), '/schedule', reason: type);
    }
  });

  test(
    "a cash desk's wallet notice leads nowhere: the history is the student's",
    () {
      final notice = _notice('CashPaymentReversed', {
        'entityType': 'AccountLog',
        'entityId': 905,
      });
      expect(notificationLocation(notice), isNull);
    },
  );

  test("a student's own mark opens the lesson's group, else the home", () {
    for (final type in NotificationTypes.studentMarks) {
      final subject = _notice(type, {
        'entityType': 'Lesson',
        'entityId': 1,
        'extra': {'groupId': '14', 'clusterGroupId': '3', 'date': '2026-12-10'},
      });
      expect(notificationLocation(subject), '/groups/14', reason: type);
      final lost = _notice(type, {'entityType': 'Lesson', 'entityId': 1});
      expect(notificationLocation(lost), '/', reason: type);
    }
  });

  test("a student's group news opens the group, a cohort the groups tab", () {
    for (final type in NotificationTypes.studentGroups) {
      final group = _notice(type, {'entityType': 'Group', 'entityId': 12});
      final cohort = _notice(type, {
        'entityType': 'ClusterGroup',
        'entityId': 3,
      });
      expect(notificationLocation(group), '/groups/12', reason: type);
      expect(notificationLocation(cohort), '/groups', reason: type);
      expect(
        notificationLocation(_notice(type, null)),
        '/groups',
        reason: type,
      );
    }
  });

  test('a discount opens the wallet: it changes what is left to pay', () {
    final notice = _notice(NotificationTypes.studentDiscountChanged, {
      'entityType': 'ClusterGroup',
      'entityId': 3,
      'extra': {'studentId': '52'},
    });
    expect(notificationLocation(notice), '/profile/wallet');
  });
}
