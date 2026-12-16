import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/classroom_timeline.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/group_attendance.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/money_day.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/monthly_trend.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/payment_status.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(dioProvider)),
);

/// The tabs of the web's dashboard (`/dashboard/*`) the staff home does not show: money by day and
/// by course, growth by month, a day's attendance, topics and homework, rooms. Admin and Manager
/// always get their own branch: [centerId] is sent only for a SuperAdmin (`null` otherwise; an Admin
/// or a Manager sending one gets 403 on some of these).
class DashboardRepository {
  DashboardRepository(this._dio);

  final Dio _dio;

  /// Every group of a day fits one page (as on the staff home).
  static const int _dayPageSize = 100;

  /// The most months `/monthly-trends` gives; asked once, shorter ranges are cut on the phone
  /// (`dashboard.md`: the endpoint is heavy).
  static const int trendMonths = 24;

  /// `GET /api/Transaction/chart-data`: each day from [from] to [to], empty days too.
  Future<MoneyDays> moneyDays({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Transaction/chart-data',
        queryParameters: {
          'startDate': formatApiDate(from),
          'endDate': formatApiDate(to),
          'centerId': ?centerId,
        },
      );
      return MoneyDays(response.dataList(MoneyDay.fromJson).nonNulls.toList());
    });
  }

  /// `POST /api/Export/finance-dynamics`: the same days, and every income and expense, in Excel.
  Future<ExcelFile> exportMoneyDays({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/finance-dynamics',
    body: {
      'filter': {
        'startDate': formatApiDate(from),
        'endDate': formatApiDate(to),
        'centerId': ?centerId,
      },
      'columns': const <String>[],
    },
    fallbackName: 'finance-dynamics_${formatApiDate(to)}.xlsx',
  );

  /// `GET /api/Dashboard/payment-debt-status` for a month: due, paid, owed.
  Future<PaymentStatus> paymentStatus({
    required DateTime month,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/payment-debt-status',
        queryParameters: {
          'year': month.year,
          'month': month.month,
          'centerId': ?centerId,
        },
      );
      return response.dataObject(
        PaymentStatus.fromJson,
        orElse: () => const PaymentStatus(),
      );
    });
  }

  /// `POST /api/Export/payment-status`: every payment row of the month and the sheet by course.
  Future<ExcelFile> exportPaymentStatus({
    required DateTime month,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/payment-status',
    body: {
      'filter': {
        'year': month.year,
        'month': month.month,
        'centerId': ?centerId,
      },
      'columns': const <String>[],
    },
    fallbackName:
        'payment-status_${month.year}-${month.month.toString().padLeft(2, '0')}.xlsx',
  );

  /// `GET /api/Course/income-stats` for a month: each course and cluster.
  Future<List<CourseIncome>> courseIncome({
    required DateTime month,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Course/income-stats',
        queryParameters: {
          'year': month.year,
          'month': month.month,
          'centerId': ?centerId,
        },
      );
      return response.dataList(CourseIncome.fromJson);
    });
  }

  /// `GET /api/Dashboard/monthly-trends`: the last [trendMonths] months, the oldest first.
  Future<List<MonthlyTrend>> monthlyTrends({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/monthly-trends',
        queryParameters: {'months': trendMonths, 'centerId': ?centerId},
      );
      return response.dataObject(
        MonthlyTrend.listFromJson,
        orElse: () => const [],
      );
    });
  }

  /// `GET /api/Dashboard/daily-group-attendance` for [date], optionally one course.
  Future<DayGroupAttendance> groupAttendance({
    required DateTime date,
    int? courseId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/daily-group-attendance',
        queryParameters: {
          'date': formatApiDate(date),
          'courseId': ?courseId,
          'centerId': ?centerId,
          'pageNumber': 1,
          'pageSize': _dayPageSize,
        },
      );
      return response.dataObject(
        DayGroupAttendance.fromJson,
        orElse: () => DayGroupAttendance.fromJson(const {}),
      );
    });
  }

  /// `POST /api/Export/attendance` for one day (and one course): the marks of the journal.
  Future<ExcelFile> exportAttendance({
    required DateTime date,
    int? courseId,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/attendance',
    body: {
      'filter': {
        'from': formatApiDate(date),
        'to': formatApiDate(date),
        'courseId': ?courseId,
        'centerId': ?centerId,
      },
      'columns': const <String>[],
    },
    fallbackName: 'attendance_${formatApiDate(date)}.xlsx',
  );

  /// `GET /api/Dashboard/today-lessons` for [date]: the whole day, the unfilled lessons first.
  Future<DayLessons> dayLessons({required DateTime date, int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/today-lessons',
        queryParameters: {'date': formatApiDate(date), 'centerId': ?centerId},
      );
      return response.dataObject(
        (day) {
          final summary = jsonObject(day['summary']);
          return DayLessons(
            summary: summary == null
                ? const DayLessonsSummary()
                : DayLessonsSummary.fromJson(summary),
            lessons: [
              for (final item in day['items'] as List? ?? const [])
                if (item is JsonObject) DayLesson.fromJson(item),
            ],
          );
        },
        orElse: () =>
            const DayLessons(summary: DayLessonsSummary(), lessons: []),
      );
    });
  }

  /// `GET /api/Schedule/timeline` for [date]: every active room and its lessons.
  Future<ClassroomTimeline> timeline({required DateTime date, int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Schedule/timeline',
        queryParameters: {
          'day': date.day,
          'month': date.month,
          'year': date.year,
          'centerId': ?centerId,
        },
      );
      return response.dataObject(
        ClassroomTimeline.fromJson,
        orElse: () => const ClassroomTimeline(classrooms: []),
      );
    });
  }
}
