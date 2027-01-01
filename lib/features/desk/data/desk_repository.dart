import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/domain/staff_birthday.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final deskRepositoryProvider = Provider<DeskRepository>(
  (ref) => DeskRepository(ref.watch(dioProvider)),
);

/// The figures of the staff home (Admin, Manager): the day's money, lessons and attendance, debts
/// and payments coming up. Admin and Manager always get their own branch, so no request names it.
class DeskRepository {
  DeskRepository(this._dio);

  final Dio _dio;

  /// Every group whose lesson started today fits one page (as on the web's desk).
  static const int _dayPageSize = 100;

  /// A week's birthdays of one branch fit one page.
  static const int _birthdaysPageSize = 50;

  /// `GET /api/Transaction/daily-summary` for yesterday and today, by Dushanbe.
  Future<CashToday> cashToday() {
    return guardApi(() async {
      final today = dushanbeToday();
      final response = await _dio.get<JsonObject>(
        '/Transaction/daily-summary',
        queryParameters: {'startDate': dushanbeYesterday(), 'endDate': today},
      );
      final days = response.dataList(CashDay.fromJson);
      CashDay? dayOf(String ymd) {
        for (final day in days) {
          final date = day.date;
          if (date != null && formatApiDate(date) == ymd) return day;
        }
        return null;
      }

      return CashToday(
        today: dayOf(today) ?? const CashDay(),
        yesterday: dayOf(dushanbeYesterday()),
      );
    });
  }

  /// `GET /api/Dashboard/daily-group-attendance`: today's started lessons, as of now.
  Future<DayAttendance> attendanceToday() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/daily-group-attendance',
        queryParameters: {'pageNumber': 1, 'pageSize': _dayPageSize},
      );
      return response.dataObject(
        DayAttendance.fromJson,
        orElse: () => DayAttendance.fromJson(const {}),
      );
    });
  }

  /// `GET /api/Dashboard/today-lessons`: the whole day by Dushanbe on one page, unfilled first.
  Future<DayLessons> lessonsToday() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/today-lessons',
        queryParameters: {'date': dushanbeToday()},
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

  /// `GET /api/User/upcoming-birthdays`: the branch's staff and teachers with a birthday in the
  /// next 7 days, today included, the nearest first.
  Future<List<StaffBirthday>> birthdays() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/User/upcoming-birthdays',
        queryParameters: {'page': 1, 'pageSize': _birthdaysPageSize},
      );
      return response.page(StaffBirthday.fromJson).data;
    });
  }

  /// `GET /api/Dashboard/debts` for [month] (this month by Dushanbe without it): one page and the
  /// month's totals. [centerId] only for the SuperAdmin, whose request must name a branch.
  Future<({DebtSummary summary, PaginatedResponse<DebtRow> page})> debts({
    required int pageNumber,
    required int pageSize,
    DateTime? month,
    int? centerId,
  }) {
    return guardApi(() async {
      final of = month ?? dushanbeNow();
      final response = await _dio.get<JsonObject>(
        '/Dashboard/debts',
        queryParameters: {
          'year': of.year,
          'month': of.month,
          'centerId': ?centerId,
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
      );
      final summary = response.dataObject(
        (data) => jsonObject(data['summary']),
        orElse: () => null,
      );
      return (
        summary: summary == null
            ? const DebtSummary()
            : DebtSummary.fromJson(summary),
        page: response.pageIn('items', DebtRow.fromJson),
      );
    });
  }

  /// `POST /api/Export/debts`: every debtor of [month] with the month's totals in the file header.
  Future<ExcelFile> exportDebts({
    required DateTime month,
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/debts',
    body: {
      'filter': {
        'year': month.year,
        'month': month.month,
        'centerId': ?centerId,
      },
      'columns': const <String>[],
    },
    fallbackName:
        'debts_${month.year}-${month.month.toString().padLeft(2, '0')}.xlsx',
  );

  /// `GET /api/Dashboard/upcoming-payments`: due in the next 7 days (today is already a debt).
  Future<({num totalAmount, PaginatedResponse<UpcomingPayment> page})>
  upcomingPayments({
    required int pageNumber,
    required int pageSize,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/upcoming-payments',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'centerId': ?centerId,
        },
      );
      final total = response.dataObject(
        (data) => data['totalAmount'],
        orElse: () => null,
      );
      return (
        totalAmount: total is num ? total : 0,
        page: response.pageIn('items', UpcomingPayment.fromJson),
      );
    });
  }
}
