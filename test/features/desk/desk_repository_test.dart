import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/day_lesson_status.dart';
import 'package:nizom_crm_mobile/features/desk/data/desk_repository.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  test('cash: today and yesterday from the daily summary', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [
        {
          'date': '2000-01-01T00:00:00',
          'income': 1,
          'expense': 2,
          'netBalance': -1,
        },
      ],
    });

    final cash = await DeskRepository(fakeDio(adapter)).cashToday();

    final request = adapter.requests.single;
    expect(request.path, '/Transaction/daily-summary');
    expect(request.queryParameters.keys, containsAll(['startDate', 'endDate']));
    // A day the server did not send is zero, and there is no yesterday.
    expect(cash.today.income, 0);
    expect(cash.today.netBalance, isNull);
    expect(cash.yesterday, isNull);
  });

  test(
    'attendance: absent students of every group, longest streak first',
    () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': {
          'summary': {
            'totalStudents': 20,
            'totalArrived': 15,
            'totalLate': 2,
            'totalAbsent': 3,
          },
          'items': [
            {
              'groupName': 'English A1',
              'absentStudents': [
                {'studentId': 1, 'fullName': 'Али', 'consecutiveAbsentDays': 1},
              ],
            },
            {
              'groupName': 'Math 5',
              'absentStudents': [
                {
                  'studentId': 2,
                  'fullName': 'Вали',
                  'phoneNumber': '+992900000124',
                  'consecutiveAbsentDays': 4,
                },
                {
                  'studentId': 3,
                  'fullName': 'Гули',
                  'consecutiveAbsentDays': 2,
                },
              ],
            },
          ],
        },
      });

      final day = await DeskRepository(fakeDio(adapter)).attendanceToday();

      expect(adapter.requests.single.path, '/Dashboard/daily-group-attendance');
      expect([for (final s in day.absent) s.fullName], ['Вали', 'Гули', 'Али']);
      expect(day.absent.first.groupName, 'Math 5');
      expect(day.absent.first.phoneNumber, '+992900000124');
      expect(day.summary.totalArrived, 15);
      // 20 students, 15 came, 3 absent: 2 not marked yet.
    },
  );

  test('lessons: summary and status of each lesson', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': {
        'summary': {
          'totalLessons': 3,
          'inProgressCount': 1,
          'missingCount': 1,
          'incompleteCount': 1,
        },
        'items': [
          {
            'lessonId': 1,
            'groupId': 41,
            'groupName': 'English A1',
            'mentorName': 'Рустам Назаров',
            'startTime': '09:00:00',
            'endTime': '10:30:00',
            'status': 0,
          },
          {'lessonId': 2, 'groupId': 42, 'groupName': 'B', 'status': 9},
        ],
      },
    });

    final day = await DeskRepository(fakeDio(adapter)).lessonsToday();

    expect(day.summary.gaps, 2);
    expect(day.summary.inProgressCount, 1);
    expect(day.lessons.first.status, DayLessonStatus.bothMissing);
    expect(day.lessons.first.status!.isGap, isTrue);
    expect(day.lessons.first.mentorName, 'Рустам Назаров');
    // An unknown status reads as none, not as a wrong one.
    expect(day.lessons.last.status, isNull);
  });

  test('debts: the month, its totals and one page of rows', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': {
        'summary': {
          'totalDebtRows': 23,
          'uniqueDebtors': 21,
          'totalBalance': 8450.0,
          'overdueCount': 19,
        },
        'items': [
          {
            'studentId': 501,
            'studentName': 'Фотима Каримова',
            'phoneNumber': null,
            'guardianPhone': '+992900000999',
            'groupName': 'English A1',
            'balance': 350.0,
            'dueDate': '2026-11-01T00:00:00',
            'isOverdue': true,
          },
        ],
      },
      'pageNumber': 1,
      'pageSize': 3,
      'totalPages': 8,
      'totalRecords': 23,
    });

    final debts = await DeskRepository(fakeDio(adapter))
        .debts(pageNumber: 1, pageSize: 3);

    final request = adapter.requests.single;
    expect(request.path, '/Dashboard/debts');
    expect(request.queryParameters, containsPair('pageSize', 3));
    expect(request.queryParameters.keys, containsAll(['year', 'month']));
    expect(debts.summary.uniqueDebtors, 21);
    expect(debts.summary.totalBalance, 8450);
    expect(debts.page.totalRecords, 23);
    expect(debts.page.hasNextPage, isTrue);
    final row = debts.page.data.single;
    expect(row.studentName, 'Фотима Каримова');
    expect(row.phoneNumber, isNull);
    expect(row.guardianPhone, '+992900000999');
    expect(row.isOverdue, isTrue);
    expect(row.dueDate, DateTime(2026, 11));
  });

  test(
    'upcoming payments: the sum of all and whether the wallet covers it',
    () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': {
          'centerId': 3,
          'days': 7,
          'totalAmount': 1750.0,
          'items': [
            {
              'studentId': 501,
              'fullName': 'Фотима Каримова',
              'groupName': 'English A1',
              'dueDate': '2026-12-10',
              'amount': 400.0,
              'walletBalance': 250.0,
            },
            {
              'studentId': 612,
              'fullName': 'Рустам Назаров',
              'groupName': 'Кластер 5',
              'dueDate': '2026-12-11',
              'amount': 900.0,
              'walletBalance': 1200.0,
            },
          ],
        },
        'pageNumber': 1,
        'pageSize': 10,
        'totalPages': 1,
        'totalRecords': 2,
      });

      final upcoming = await DeskRepository(fakeDio(adapter))
          .upcomingPayments(pageNumber: 1, pageSize: 10);

      expect(adapter.requests.single.path, '/Dashboard/upcoming-payments');
      expect(upcoming.totalAmount, 1750);
      expect(upcoming.page.totalRecords, 2);
      expect(upcoming.page.data.first.coveredByWallet, isFalse);
      expect(upcoming.page.data.last.coveredByWallet, isTrue);
      expect(upcoming.page.data.first.dueDate, DateTime(2026, 12, 10));
    },
  );

  test('debts without data: an empty page and zero totals', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
    final debts = await DeskRepository(fakeDio(adapter))
        .debts(pageNumber: 1, pageSize: 3);
    expect(debts.page.data, isEmpty);
    expect(debts.summary.uniqueDebtors, 0);
  });

  test('debts of another month: its year, month and branch', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': {'summary': {}, 'items': []},
    });

    await DeskRepository(fakeDio(adapter)).debts(
      pageNumber: 2,
      pageSize: 12,
      month: DateTime(2026, 10),
      centerId: 3,
    );

    final query = adapter.requests.single.queryParameters;
    expect(query['year'], 2026);
    expect(query['month'], 10);
    expect(query['centerId'], 3);
    expect(query['pageNumber'], 2);
  });

  test('Excel of the debtors: the chosen month, default columns', () async {
    final adapter = FakeHttpAdapter.json({});

    await DeskRepository(fakeDio(adapter))
        .exportDebts(month: DateTime(2026, 10));

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Export/debts');
    expect((request.data as Map)['filter'], {'year': 2026, 'month': 10});
    expect((request.data as Map)['columns'], isEmpty);
  });
}
