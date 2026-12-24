import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/dashboard/data/dashboard_repository.dart';

import '../../support/fake_http_adapter.dart';
import 'dashboard_fixtures.dart';

void main() {
  test('money by day: start and end dates, sums of the days', () async {
    final adapter = FakeHttpAdapter.json(moneyDaysBody);
    final days = await DashboardRepository(fakeDio(adapter))
        .moneyDays(from: DateTime(2026, 12), to: DateTime(2026, 12, 3));

    final request = adapter.requests.single;
    expect(request.path, '/Transaction/chart-data');
    expect(request.queryParameters, {
      'startDate': '2026-12-01',
      'endDate': '2026-12-03',
    });
    expect(days.map((day) => day.income), [3000, 0, 2000]);
    expect(days.map((day) => day.expense), [1000, 0, 500]);
    expect(days[1].isEmpty, isTrue);
  });

  test('payment status: year and month, the summary of data', () async {
    final adapter = FakeHttpAdapter.json(paymentStatusBody);
    final status = await DashboardRepository(fakeDio(adapter))
        .paymentStatus(month: DateTime(2026, 12), centerId: 4);

    final request = adapter.requests.single;
    expect(request.path, '/Dashboard/payment-debt-status');
    expect(request.queryParameters, {'year': 2026, 'month': 12, 'centerId': 4});
    expect(status.paidPercentage, 75);
    expect(status.debtAmount, 5000);
  });

  test('income by course: an Admin gets no salary', () async {
    final adapter = FakeHttpAdapter.json(courseIncomeBody);
    final courses = await DashboardRepository(fakeDio(adapter))
        .courseIncome(month: DateTime(2026, 12));

    expect(adapter.requests.single.path, '/Course/income-stats');
    expect(courses.first.salary, isNull);
    expect(courses.last.isCluster, isTrue);
    expect(courses.last.net, 5000);
  });

  test('monthly trends: 24 months, the current one marked', () async {
    final adapter = FakeHttpAdapter.json(trendsBody);
    final months = await DashboardRepository(fakeDio(adapter)).monthlyTrends();

    final request = adapter.requests.single;
    expect(request.path, '/Dashboard/monthly-trends');
    expect(request.queryParameters['months'], 24);
    expect(months.map((m) => m.isCurrent), [false, true]);
    expect(months.first.month, DateTime(2026, 11));
  });

  test('group attendance: the day, the course and one page', () async {
    final adapter = FakeHttpAdapter.json(groupAttendanceBody);
    final day = await DashboardRepository(fakeDio(adapter))
        .groupAttendance(date: DateTime(2026, 12, 15), courseId: 2);

    final query = adapter.requests.single.queryParameters;
    expect(adapter.requests.single.path, '/Dashboard/daily-group-attendance');
    expect(query['date'], '2026-12-15');
    expect(query['courseId'], 2);
    expect(query['pageNumber'], 1);
    expect(day.groups.single.absentStudents.single.consecutiveAbsentDays, 3);
  });

  test('lessons of a day: the date is sent', () async {
    final adapter = FakeHttpAdapter.json(dayLessonsBody);
    final day = await DashboardRepository(fakeDio(adapter))
        .dayLessons(date: DateTime(2026, 12, 14));

    expect(adapter.requests.single.path, '/Dashboard/today-lessons');
    expect(adapter.requests.single.queryParameters, {'date': '2026-12-14'});
    expect(day.lessons, hasLength(2));
    expect(day.lessons.first.isSubstitution, isTrue);
  });

  test('rooms of a day: day, month and year; lessons by time', () async {
    final adapter = FakeHttpAdapter.json(timelineBody);
    final timeline = await DashboardRepository(fakeDio(adapter))
        .timeline(date: DateTime(2026, 12, 15));

    expect(adapter.requests.single.path, '/Schedule/timeline');
    expect(adapter.requests.single.queryParameters, {
      'day': 15,
      'month': 12,
      'year': 2026,
    });
    expect(timeline.conflicts, 2);
    expect(timeline.classrooms.first.lessons.map((l) => l.startTime), [
      '09:00',
      '14:00',
    ]);
  });

  test('Excel of the attendance: one day as from and to', () async {
    final adapter = FakeHttpAdapter.json({});
    await DashboardRepository(fakeDio(adapter))
        .exportAttendance(date: DateTime(2026, 12, 15), courseId: 2);

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Export/attendance');
    expect((request.data as Map)['filter'], {
      'from': '2026-12-15',
      'to': '2026-12-15',
      'courseId': 2,
    });
  });
}
