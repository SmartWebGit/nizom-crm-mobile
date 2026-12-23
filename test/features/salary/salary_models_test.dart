import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_failures.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_target.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_unpaid_mentor.dart';
import 'package:nizom_crm_mobile/features/unmarked/domain/unmarked_filter.dart';

import 'support/salary_samples.dart';

void main() {
  group('a record', () {
    test('keeps out what this app does not know', () {
      final record = PayrollRecord.fromJson(
        recordJson(
          adjustments: [
            {'id': 5, 'type': 0, 'amount': 400},
            {'id': 6, 'type': 99, 'amount': 1},
          ],
          extra: {
            'events': [
              {'kind': 0},
              {'kind': 42},
              'broken',
            ],
          },
        ),
      );
      expect(record.lines, hasLength(1));
      expect(record.adjustments, hasLength(1));
      expect(record.events, hasLength(1));
    });

    test('is closed for changes once approved', () {
      PayrollRecord of(int status) =>
          PayrollRecord.fromJson(recordJson(status: status));
      expect(
        [for (var s = 0; s <= 4; s++) of(s).isLocked],
        [false, false, true, true, false],
      );
      expect(
        [for (var s = 0; s <= 4; s++) of(s).isCalculated],
        [false, true, true, true, false],
      );
    });

    test('splits late payments from its own lines, the oldest month first', () {
      Map<String, Object?> late(int month, String group) => lineJson(
        kind: 5,
        extra: {'sourceMonth': month, 'sourceYear': 2026, 'groupName': group},
      );
      final record = PayrollRecord.fromJson(
        recordJson(
          lines: [late(7, 'B'), lineJson(), late(6, 'B'), late(7, 'A')],
        ),
      );
      expect(record.ownLines, hasLength(1));
      expect(
        [
          for (final line in record.lateLines)
            (line.sourcePeriod, line.groupName),
        ],
        [('06.2026', 'B'), ('07.2026', 'A'), ('07.2026', 'B')],
      );
    });

    test('counts what the corrected lines changed, to the diram', () {
      final record = PayrollRecord.fromJson(
        recordJson(
          adjustments: [
            {'id': 1, 'type': 5, 'amount': 100},
            {'id': 2, 'type': 6, 'amount': -30.1},
            {'id': 3, 'type': 7, 'amount': 0.4},
          ],
          extra: {'correctionsAmount': -129.7},
        ),
      );
      // −129.70 without the line of one's own (−30.10) and the rounding (+0.40).
      expect(record.lineCorrectionsAmount, -100);
      // A corrected line is told on the line itself, not in the list.
      expect(record.ownAdjustments.map((item) => item.type), [
        PayrollAdjustmentType.manualLine,
        PayrollAdjustmentType.rounding,
      ]);
    });

    test('adds up the lessons nobody marked, group by group', () {
      final record = PayrollRecord.fromJson(
        recordJson(
          extra: {
            'groups': [
              {'groupId': 1, 'groupName': 'A', 'unconfirmedLessonCount': 2},
              {'groupId': 2, 'groupName': 'B'},
              {'groupId': 3, 'groupName': 'C', 'unconfirmedLessonCount': 1},
            ],
          },
        ),
      );
      expect(record.unconfirmedLessonCount, 3);
    });
  });

  test('a line knows whether it covers the whole of its month', () {
    bool whole(String? from, String? to) => PayrollLine.fromJson(
      lineJson(extra: {'periodFrom': from, 'periodTo': to}),
    ).coversWholeMonth;
    expect(whole('2026-02-01', '2026-02-28'), isTrue);
    expect(whole('2028-02-01', '2028-02-29'), isTrue);
    expect(whole('2026-12-01', '2026-12-31'), isTrue);
    expect(whole('2026-12-01', '2026-12-30'), isFalse);
    expect(whole('2026-12-05', '2026-12-31'), isFalse);
    expect(whole(null, null), isTrue);
  });

  test('a correction takes money away or adds it', () {
    num signed(int type, num amount) =>
        PayrollAdjustment.fromJson({'id': 1, 'type': type, 'amount': amount})
            .signedAmount;
    expect(
      [for (var type = 0; type <= 4; type++) signed(type, 50)],
      [50, -50, -50, 50, -50],
    );
    expect(signed(6, -30), -30);
    expect(signed(7, 0.4), 0.4);
  });

  group('where a correction goes', () {
    test('an open month: the record itself', () {
      final target = PayrollTarget.ofRecord(
        PayrollRecord.fromJson(recordJson()),
      );
      expect(target.isNextMonth, isFalse);
      expect(target.toJson(centerId: 3), {'payrollRecordId': 41});
    });

    test('a closed month: the next one, marked as its correction', () {
      final target = PayrollTarget.ofRecord(
        PayrollRecord.fromJson(
          recordJson(status: 3, extra: {'month': 12, 'year': 2026}),
        ),
      );
      expect(target.isNextMonth, isTrue);
      expect(target.toJson(centerId: 3), {
        'mentorId': 1,
        'month': 1,
        'year': 2027,
        'centerId': 3,
        'correctsPayrollRecordId': 41,
      });
    });

    test('a person without a record: they and the month', () {
      final target = PayrollTarget.ofRow(
        PayrollCloseRow.fromJson(closeRowJson(employeeId: 5)),
        month: 8,
        year: 2026,
      );
      expect(target.isNextMonth, isFalse);
      expect(target.toJson(), {'employeeUserId': 5, 'month': 8, 'year': 2026});
    });
  });

  test('a closing row reads its status, level, action and known reasons', () {
    final row = PayrollCloseRow.fromJson(
      closeRowJson(
        recordId: 41,
        status: 1,
        level: 1,
        action: 1,
        net: 3400,
        issues: [
          {'code': 2, 'level': 1},
          {'code': 4, 'level': 1, 'count': 2},
          {'code': 99, 'level': 2},
        ],
      ),
    );
    expect(row.status, PayrollStatus.calculated);
    expect(row.level, PayrollCloseLevel.attention);
    expect(row.nextAction, PayrollCloseAction.approve);
    expect(row.issues.map((i) => i.code), [
      PayrollCloseIssue.stale,
      PayrollCloseIssue.unconfirmedLessons,
    ]);
    expect(row.issues.last.count, 2);
  });

  test('a row without a record has no status', () {
    final row = PayrollCloseRow.fromJson(closeRowJson(level: 2, action: 0));
    expect(row.recordId, isNull);
    expect(row.status, isNull);
    expect(row.nextAction, PayrollCloseAction.calculate);
  });

  test('a row of the month: what it is waiting for', () {
    final row = PayrollCloseRow.fromJson(
      closeRowJson(
        recordId: 41,
        status: 1,
        issues: [
          {'code': 2, 'level': 1},
          {
            'code': 4,
            'level': 1,
            'count': 2,
            'dates': ['2026-08-04T00:00:00', 'broken', '2026-08-06T00:00:00'],
          },
        ],
      ),
    );
    expect(row.isStale, isTrue);
    expect(row.isNotCalculated, isFalse);
    expect(row.isLocked, isFalse);
    expect(row.unconfirmedLessonCount, 2);
    expect(row.issues.last.dates, [DateTime(2026, 8, 4), DateTime(2026, 8, 6)]);
    expect(PayrollCloseRow.fromJson(closeRowJson()).isNotCalculated, isTrue);
    expect(
      PayrollCloseRow.fromJson(closeRowJson(recordId: 1, status: 0))
          .isNotCalculated,
      isTrue,
    );
  });

  test('a teacher without a contract: the lessons, their days and groups', () {
    final month = PayrollMonthClose.fromJson(monthCloseJson(const []));
    expect(
      month.mentorsWithoutContract.single,
      PayrollUnpaidMentor(
        mentorId: 9,
        fullName: 'Саидов Бехруз',
        lessonCount: 2,
        heldLessonCount: 1,
        firstDate: DateTime(2026, 8, 4),
        lastDate: DateTime(2026, 8, 18),
        groups: const ['IELTS-2 (2)'],
      ),
    );
  });

  test('the bulk answer lists the refusals with their reasons', () {
    final result = PayrollBulkResult.fromJson({
      'requested': 3,
      'succeeded': 1,
      'items': [
        {'success': true, 'fullName': 'A'},
        {'success': false, 'fullName': 'B', 'message': 'К выплате -500'},
        {'success': false, 'fullName': null, 'message': null},
      ],
    });
    expect(result.failed, 2);
    expect(result.failures, const [
      (name: 'B', message: 'К выплате -500'),
      (name: '', message: null),
    ]);
  });

  group("the link to a teacher's unmarked lessons", () {
    UnmarkedFilter? open(String link) =>
        UnmarkedFilter.fromLink(Uri.parse(link).queryParameters);

    test('a past month is narrowed to the whole of it', () {
      final filter = open(
        AppRoutes.unmarkedLessonsOf(mentorId: 45, month: 2, year: 2026),
      )!;
      expect(filter.mentorId, 45);
      expect(filter.from, DateTime(2026, 2));
      expect(filter.to, DateTime(2026, 2, 28));
    });

    test('the month going on has no end: the server stops at yesterday', () {
      final today = parseDay(dushanbeToday())!;
      final filter = open(
        AppRoutes.unmarkedLessonsOf(
          mentorId: 45,
          month: today.month,
          year: today.year,
        ),
      )!;
      expect(filter.from, DateTime(today.year, today.month));
      expect(filter.to, isNull);
    });

    test('a plain link has no filter', () {
      expect(open(AppRoutes.unmarkedLessons), isNull);
      expect(open('/unmarked-lessons?from=broken&mentorId=x'), isNull);
    });
  });
}
