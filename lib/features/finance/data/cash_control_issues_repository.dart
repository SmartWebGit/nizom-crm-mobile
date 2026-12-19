import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_query.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final cashControlIssuesRepositoryProvider =
    Provider<CashControlIssuesRepository>(
      (ref) => CashControlIssuesRepository(ref.watch(dioProvider)),
    );

/// The lists behind the counters of the cash control's summary and the cash expenses
/// (`/api/CashControl/*`, `nizom-docs/api/cash-control.md`); Manager and SuperAdmin only.
class CashControlIssuesRepository {
  CashControlIssuesRepository(this._dio);

  final Dio _dio;

  /// `GET /sms-problems`: payment SMS the client did not get, newest first.
  Future<PaginatedResponse<SmsProblem>> smsProblems({
    required DateTime from,
    required DateTime to,
    required int pageNumber,
    required int pageSize,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/sms-problems',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ...cashControlPeriod(from, to, centerId),
        },
      );
      return response.page(SmsProblem.fromJson);
    });
  }

  /// `GET /suspicious-phones`: numbers of employees on students, shared numbers and numbers just
  /// changed. No pages.
  Future<List<SuspiciousPhone>> suspiciousPhones({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/suspicious-phones',
        queryParameters: cashControlPeriod(from, to, centerId),
      );
      return response.dataList(SuspiciousPhone.fromJson);
    });
  }

  /// `GET /charge-anomalies`: monthly charges that look wrong, for periods that began in the
  /// period. No pages.
  Future<List<ChargeAnomaly>> chargeAnomalies({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/charge-anomalies',
        queryParameters: cashControlPeriod(from, to, centerId),
      );
      return response.dataList(ChargeAnomaly.fromJson);
    });
  }

  /// `GET /attending-not-paying`: students who were at the lessons while their days are not paid.
  Future<PaginatedResponse<AttendingNotPaying>> attendingNotPaying({
    required DateTime from,
    required DateTime to,
    required int pageNumber,
    required int pageSize,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/attending-not-paying',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ...cashControlPeriod(from, to, centerId),
        },
      );
      return response.page(AttendingNotPaying.fromJson);
    });
  }

  /// `GET /expenses`: what was paid out of the cash desk, by employee.
  Future<PaginatedResponse<CashExpense>> expenses({
    required DateTime from,
    required DateTime to,
    required int pageNumber,
    required int pageSize,
    int? cashierId,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/CashControl/expenses',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._expensesFilter(
            from: from,
            to: to,
            cashierId: cashierId,
            centerId: centerId,
          ),
        },
      );
      return response.page(CashExpense.fromJson);
    });
  }

  Map<String, Object?> _expensesFilter({
    required DateTime from,
    required DateTime to,
    required int? cashierId,
    required int? centerId,
  }) => {...cashControlPeriod(from, to, centerId), 'cashierId': ?cashierId};

  /// `POST /Export/cash-control/sms-problems`.
  Future<ExcelFile> exportSmsProblems({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) => exportCashControlTab(
    _dio,
    'sms-problems',
    cashControlPeriod(from, to, centerId),
  );

  /// `POST /Export/cash-control/expenses`.
  Future<ExcelFile> exportExpenses({
    required DateTime from,
    required DateTime to,
    int? cashierId,
    int? centerId,
  }) => exportCashControlTab(
    _dio,
    'expenses',
    _expensesFilter(
      from: from,
      to: to,
      cashierId: cashierId,
      centerId: centerId,
    ),
  );

  /// `POST /Export/cash-control/charge-anomalies`.
  Future<ExcelFile> exportChargeAnomalies({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) => exportCashControlTab(
    _dio,
    'charge-anomalies',
    cashControlPeriod(from, to, centerId),
  );

  /// `POST /Export/cash-control/attending-not-paying`.
  Future<ExcelFile> exportAttendingNotPaying({
    required DateTime from,
    required DateTime to,
    int? centerId,
  }) => exportCashControlTab(
    _dio,
    'attending-not-paying',
    cashControlPeriod(from, to, centerId),
  );
}
