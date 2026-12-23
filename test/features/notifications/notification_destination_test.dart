import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_destination.dart';

AppNotification _notice(
  String type,
  Map<String, dynamic>? data, {
  String? createdAt,
}) => AppNotification.fromJson({
  'id': 1,
  'type': type,
  'title': 'Title',
  'body': 'Body',
  'data': data,
  'createdAt': createdAt,
});

/// What the notice opens for a mentor, a student, a manager, an admin.
String? _mentorOpens(AppNotification notice) =>
    notificationLocation(notice, Role.mentor);

String? _studentOpens(AppNotification notice) =>
    notificationLocation(notice, Role.student);

String? _managerOpens(AppNotification notice) =>
    notificationLocation(notice, Role.manager);

String? _adminOpens(AppNotification notice) =>
    notificationLocation(notice, Role.admin);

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
    expect(_mentorOpens(plain), '/groups/12/journal');
    expect(_mentorOpens(subject), '/groups/14/journal');
  });

  test('a lesson without its group leads nowhere', () {
    final notice = _notice(NotificationTypes.lessonCancelled, {
      'entityType': 'Lesson',
      'entityId': 9031,
    });
    expect(_mentorOpens(notice), isNull);
  });

  test('group, cluster cohort and payroll record open their screens', () {
    expect(
      _mentorOpens(
        _notice('GroupScheduleChanged', {'entityType': 'Group', 'entityId': 7}),
      ),
      '/groups/7',
    );
    expect(
      _mentorOpens(
        _notice('GroupStudentsAdded', {
          'entityType': 'ClusterGroup',
          'entityId': 4,
        }),
      ),
      '/cluster-groups/4',
    );
    expect(
      _mentorOpens(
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
      _mentorOpens(
        _notice(NotificationTypes.payrollApproved, {
          'entityType': 'PayrollRecord',
          'entityId': 12,
        }),
      ),
      '/my-salary/12',
    );
    expect(
      _mentorOpens(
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
      expect(_mentorOpens(notice), '/my-salary', reason: type);
    }
  });

  test('a transfer between cluster cohorts opens the target cohort', () {
    final notice = _notice(NotificationTypes.transferredIn, {
      'entityType': 'Student',
      'entityId': 5,
      'extra': {'sourceClusterGroupId': '1', 'targetClusterGroupId': '2'},
    });
    expect(_mentorOpens(notice), '/cluster-groups/2');
  });

  test('a task notice opens the task card; without an id it leads nowhere', () {
    expect(
      _mentorOpens(
        _notice('TaskAssigned', {'entityType': 'Task', 'entityId': 3}),
      ),
      '/tasks/3',
    );
    expect(
      _mentorOpens(_notice('TaskOverdue', {'entityType': 'Task'})),
      isNull,
    );
  });

  test('a new complaint opens the complaints, which wait in "New"', () {
    expect(
      _managerOpens(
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
      _mentorOpens(
        _notice(NotificationTypes.transferredOut, {
          'entityType': 'Student',
          'entityId': 5,
          'extra': {'targetGroupId': '2'},
        }),
      ),
      isNull,
    );
    expect(_mentorOpens(_notice('Whatever', null)), isNull);
  });

  test(
    'a student money notice opens the wallet history, whatever its link',
    () {
      expect(
        _studentOpens(
          _notice(NotificationTypes.studentWalletTopUp, {
            'entityType': 'AccountLog',
            'entityId': 905,
          }),
        ),
        '/profile/wallet',
      );
      expect(
        _studentOpens(
          _notice(NotificationTypes.studentInsufficientFunds, {
            'entityType': 'Group',
            'entityId': 12,
          }),
        ),
        '/profile/wallet',
      );
      expect(
        _studentOpens(_notice(NotificationTypes.studentWalletCharged, null)),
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
      expect(_studentOpens(notice), '/schedule', reason: type);
    }
  });

  test("a cancellation in the cash desk opens its day's cancellations", () {
    for (final type in ['CashPaymentReversed', 'CashMoneyRefunded']) {
      final notice = _notice(type, {
        'entityType': 'AccountLog',
        'entityId': 905,
        // 02:30 of the 13th in Dushanbe.
      }, createdAt: '2026-12-12T21:30:00Z');
      expect(
        _managerOpens(notice),
        '/cash-control?tab=corrections&from=2026-12-13&to=2026-12-13',
        reason: type,
      );
      // The cashier must not read the control of themselves.
      expect(_adminOpens(notice), isNull, reason: type);
    }
  });

  test('the cash digest opens its own day', () {
    final notice = _notice('CashDailyDigest', {
      'entityType': 'DailyDigest',
      'entityId': 20261205,
    }, createdAt: '2026-12-06T03:00:00Z');
    expect(
      _managerOpens(notice),
      '/cash-control?from=2026-12-05&to=2026-12-05',
    );
    final lost = _notice('CashDailyDigest', {'entityType': 'DailyDigest'});
    expect(_managerOpens(lost), '/cash-control');
  });

  test('the staff kinds open their screens', () {
    expect(
      _adminOpens(
        _notice('CandidateCreated', {'entityType': 'Candidate', 'entityId': 4}),
      ),
      '/candidates',
    );
    expect(
      _managerOpens(
        _notice('SmsBalanceLow', {'entityType': 'Center', 'entityId': 1}),
      ),
      '/settings/sms-logs?tab=balance',
    );
    expect(
      _adminOpens(
        _notice('UnmarkedLessonsDigest', {
          'extra': {'date': '2026-12-12'},
        }),
      ),
      '/unmarked-lessons',
    );
    expect(
      _managerOpens(
        _notice('PayrollApproved', {
          'entityType': 'PayrollRecord',
          'entityId': 55,
        }),
      ),
      '/finance/salary/records/55',
    );
  });

  test('a silent receipt printer opens the printers', () {
    final notice = _notice('ReceiptPrinterOffline', {
      'entityType': 'ReceiptAgent',
      'entityId': 2,
    });
    expect(_managerOpens(notice), '/settings/printers');
    expect(_mentorOpens(notice), isNull);
  });

  test('a failed receipt opens the student, or the expenses', () {
    final wallet = _notice('PrintJobFailed', {
      'entityType': 'ReceiptPrintJob',
      'entityId': 9,
      'extra': {'accountLogId': '3', 'studentId': '52'},
    });
    final expense = _notice('PrintJobFailed', {
      'entityType': 'ReceiptPrintJob',
      'entityId': 9,
      'extra': {'transactionId': '8'},
    });
    final old = _notice('PrintJobFailed', {'entityType': 'ReceiptPrintJob'});
    expect(_adminOpens(wallet), '/students/52');
    expect(_adminOpens(expense), '/finance/expenses');
    expect(_adminOpens(old), isNull);
  });

  test("a mentor's evening reminder opens Today with the unmarked lessons", () {
    final notice = _notice(NotificationTypes.unmarkedReminder, {
      'extra': {'date': '2026-12-12'},
    });
    expect(_mentorOpens(notice), '/');
  });

  test('a lesson plan sent back opens its group', () {
    final notice = _notice('LessonPlanReturned', {
      'entityType': 'GroupLessonPlan',
      'entityId': 6,
      'extra': {'groupId': '12'},
    });
    expect(_mentorOpens(notice), '/groups/12');
  });

  test('a screen the role may not open is no link; no role, no link', () {
    final complaint = _notice('CashNewComplaint', {
      'entityType': 'ReceiptComplaint',
      'entityId': 7,
    });
    expect(_managerOpens(complaint), '/complaints');
    expect(_adminOpens(complaint), isNull);
    expect(notificationLocation(complaint, null), isNull);
  });

  test("a student's own mark opens the lesson's group, else the home", () {
    for (final type in NotificationTypes.studentMarks) {
      final subject = _notice(type, {
        'entityType': 'Lesson',
        'entityId': 1,
        'extra': {'groupId': '14', 'clusterGroupId': '3', 'date': '2026-12-10'},
      });
      expect(_studentOpens(subject), '/groups/14', reason: type);
      final lost = _notice(type, {'entityType': 'Lesson', 'entityId': 1});
      expect(_studentOpens(lost), '/', reason: type);
    }
  });

  test("a student's group news opens the group, a cohort the groups tab", () {
    for (final type in NotificationTypes.studentGroups) {
      final group = _notice(type, {'entityType': 'Group', 'entityId': 12});
      final cohort = _notice(type, {
        'entityType': 'ClusterGroup',
        'entityId': 3,
      });
      expect(_studentOpens(group), '/groups/12', reason: type);
      expect(_studentOpens(cohort), '/groups', reason: type);
      expect(_studentOpens(_notice(type, null)), '/groups', reason: type);
    }
  });

  test('a discount opens the wallet: it changes what is left to pay', () {
    final notice = _notice(NotificationTypes.studentDiscountChanged, {
      'entityType': 'ClusterGroup',
      'entityId': 3,
      'extra': {'studentId': '52'},
    });
    expect(_studentOpens(notice), '/profile/wallet');
  });
}
