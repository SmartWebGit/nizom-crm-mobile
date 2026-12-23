import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_failures.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_month_sums.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';

final salaryRepositoryProvider = Provider<SalaryRepository>(
  (ref) => SalaryRepository(ref.watch(dioProvider)),
);

/// `/api/Payroll` (`nizom-docs/api/salary.md`, `payroll-month-close.md`): the month, the card, and
/// the steps from the calculation to the payout. Bonuses, fines and corrections are in
/// `SalaryCorrectionsRepository`. Roles: SuperAdmin and Manager; a Manager works in their own
/// branch, a SuperAdmin names it in [centerId] every time.
class SalaryRepository {
  SalaryRepository(this._dio);

  final Dio _dio;

  /// `GET /Payroll/month-close`: everyone of the branch with a contract in the month.
  Future<PayrollMonthClose> monthClose({
    required int month,
    required int year,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Payroll/month-close',
        queryParameters: {'month': month, 'year': year, 'centerId': ?centerId},
      );
      return response.dataObject(
        PayrollMonthClose.fromJson,
        missing: const ApiException(
          kind: ApiErrorKind.notFound,
          statusCode: 404,
        ),
      );
    });
  }

  /// The `statistics` of `GET /Payroll/records/paginated`: what the month's money is made of. The
  /// records themselves are not needed here, so the page is one row long.
  Future<PayrollMonthSums> monthSums({
    required int month,
    required int year,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Payroll/records/paginated',
        queryParameters: {
          'month': month,
          'year': year,
          'pageNumber': 1,
          'pageSize': 1,
          'centerId': ?centerId,
        },
      );
      return response.dataObject(
        (json) => PayrollMonthSums.fromJson(
          jsonObject(json['statistics']) ?? const {},
        ),
      );
    });
  }

  /// `POST /Export/payroll`: the month's salary of the whole active staff (a person with nothing
  /// counted yet is a row with zeros), narrowed by [search] (Manager, SuperAdmin; the columns are
  /// the server's default).
  Future<ExcelFile> exportMonth({
    required int month,
    required int year,
    String search = '',
    int? centerId,
  }) => downloadExcel(
    _dio,
    '/Export/payroll',
    body: {
      'filter': {
        'month': month,
        'year': year,
        if (search.isNotEmpty) 'search': search,
        'centerId': ?centerId,
      },
      'columns': const <String>[],
    },
    fallbackName: 'payroll_$year-${month.toString().padLeft(2, '0')}.xlsx',
  );

  /// `GET /Payroll/records/{id}`: the card with its lines, corrections and history.
  Future<PayrollRecord> record(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Payroll/records/$id');
      return response.dataObject(
        PayrollRecord.fromJson,
        missing: const ApiException(
          kind: ApiErrorKind.notFound,
          statusCode: 404,
        ),
      );
    });
  }

  /// The page of the payout's online receipt, whole and ready to send: the server builds it
  /// (`receiptUrl` of `GET /Payroll/records/{id}/payslip`, `nizom-docs/api/online-receipt.md`).
  /// `null` before the payout.
  Future<String?> receiptUrl(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Payroll/records/$id/payslip',
      );
      return response.dataObject((json) => nonEmptyString(json['receiptUrl']));
    });
  }

  /// `GET /Payroll/records/{id}/payslip/pdf`: one payslip as a PDF file built by the server.
  Future<Uint8List> payslipPdf(int id) =>
      _pdf('/Payroll/records/$id/payslip/pdf');

  /// `GET /Payroll/payslips/pdf`: every payslip of the month in one PDF, a person to a page. A month
  /// with nothing counted answers 404.
  Future<Uint8List> payslipsPdf({
    required int month,
    required int year,
    int? centerId,
  }) => _pdf(
    '/Payroll/payslips/pdf',
    query: {'month': month, 'year': year, 'centerId': ?centerId},
  );

  Future<Uint8List> _pdf(String path, {Map<String, Object?>? query}) {
    return guardApi(() async {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: query,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return Uint8List.fromList(bytes);
    });
  }

  /// `POST /Payroll/calculate-all`: counts everyone with a contract; the approved and paid stay.
  /// Answers the people who could not be counted, each with the server's reason.
  Future<List<PayrollFailure>> calculateAll({
    required int month,
    required int year,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/Payroll/calculate-all',
        queryParameters: {'month': month, 'year': year, 'centerId': ?centerId},
      );
      return response
          .dataList(
            (json) => (
              name: trimmedString(json['fullName']),
              message: nonEmptyString(json['calculationError']),
            ),
          )
          .where((row) => row.message != null)
          .toList();
    });
  }

  /// `POST /Payroll/calculate`: one person (a teacher or an employee) for the month.
  Future<void> calculate({
    int? mentorId,
    int? employeeUserId,
    required int month,
    required int year,
    int? centerId,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/calculate',
        data: {
          'mentorId': ?mentorId,
          'employeeUserId': ?employeeUserId,
          'month': month,
          'year': year,
          'centerId': ?centerId,
        },
      );
    });
  }

  /// `POST /Payroll/{id}/approve`: a negative sum to pay is refused (`PAYROLL_NEGATIVE_NET`).
  /// The payout is rounded to whole somoni unless [useExactAmounts].
  Future<void> approve(int id, {bool useExactAmounts = false}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/$id/approve',
        queryParameters: {'useExactAmounts': useExactAmounts},
      );
    });
  }

  /// `POST /Payroll/{id}/unapprove` (SuperAdmin, Manager); a paid month cannot be unapproved.
  Future<void> unapprove(int id, String reason) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/$id/unapprove',
        data: {'reason': reason},
      );
    });
  }

  /// `POST /Payroll/{id}/pay`: money leaves the cash desk, so the request carries
  /// [idempotencyKey] (one per press, the same on a resend; `nizom-docs/api/idempotency.md`).
  Future<void> pay(
    int id, {
    required PaymentMethod method,
    String notes = '',
    required String idempotencyKey,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/$id/pay',
        data: {
          'paymentMethod': method.value,
          if (notes.isNotEmpty) 'notes': notes,
        },
        options: withIdempotencyKey(idempotencyKey),
      );
    });
  }

  /// `POST /Payroll/approve-bulk`: up to 200 records; each goes alone, a refusal of one stops no
  /// other.
  Future<PayrollBulkResult> approveBulk(
    List<int> ids, {
    bool useExactAmounts = false,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/Payroll/approve-bulk',
        data: {'recordIds': ids, 'useExactAmounts': useExactAmounts},
      );
      return response.dataObject(PayrollBulkResult.fromJson);
    });
  }

  /// `POST /Payroll/pay-bulk`: pays the approved ones with one method, a record apiece.
  Future<PayrollBulkResult> payBulk(
    List<int> ids, {
    required PaymentMethod method,
    String notes = '',
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/Payroll/pay-bulk',
        data: {
          'recordIds': ids,
          'paymentMethod': method.value,
          if (notes.isNotEmpty) 'notes': notes,
        },
      );
      return response.dataObject(PayrollBulkResult.fromJson);
    });
  }
}
