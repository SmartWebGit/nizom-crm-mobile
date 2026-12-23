import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_target.dart';

final salaryCorrectionsRepositoryProvider =
    Provider<SalaryCorrectionsRepository>(
      (ref) => SalaryCorrectionsRepository(ref.watch(dioProvider)),
    );

/// What people change in a counted month by hand (`nizom-docs/api/payroll-corrections.md`): a
/// bonus, a fine, an advance, a line of one's own, the sum of a counted line, a carried debt.
/// An approved or paid month refuses all of it with 409 `PAYROLL_LOCKED`. Roles: SuperAdmin, Manager.
class SalaryCorrectionsRepository {
  SalaryCorrectionsRepository(this._dio);

  final Dio _dio;

  /// `POST /Payroll/adjustments`: a bonus, a fine or an advance (the advance is paid from the
  /// cash desk at once). [target] without a record creates a draft of that month.
  Future<void> add({
    required PayrollTarget target,
    required PayrollAdjustmentType type,
    required num amount,
    required String reason,
    int? centerId,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/adjustments',
        data: {
          ...target.toJson(centerId: centerId),
          'type': type.value,
          'amount': amount,
          'reason': reason,
        },
      );
    });
  }

  /// `POST /Payroll/manual-lines`: a line with a [title] of its own; [amount] is signed.
  Future<void> addManualLine({
    required PayrollTarget target,
    required String title,
    required num amount,
    required String reason,
    int? centerId,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/manual-lines',
        data: {
          ...target.toJson(centerId: centerId),
          'title': title,
          'amount': amount,
          'reason': reason,
        },
      );
    });
  }

  /// `GET /Payroll/manual-line-titles`: the branch's usual titles of such lines, the frequent first.
  Future<List<String>> manualLineTitles() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Payroll/manual-line-titles',
      );
      return response.dataStrings();
    });
  }

  /// `POST /Payroll/line-corrections`: the final sum of a counted line; zero = not paid. A second
  /// one for the same line replaces the first. 404 `PAYROLL_LINE_NOT_FOUND`: the calculation has
  /// changed under the open card.
  Future<void> correctLine({
    required int recordId,
    required String lineKey,
    required num amount,
    required String reason,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/line-corrections',
        data: {
          'payrollRecordId': recordId,
          'lineKey': lineKey,
          'amount': amount,
          'reason': reason,
        },
      );
    });
  }

  /// `PUT /Payroll/adjustments/{id}`: another sum or reason. The same sum of a line correction
  /// means "seen, keep it" and clears its warning. An advance cannot be changed, only deleted.
  Future<void> update(
    int id, {
    required num amount,
    required String reason,
    String? title,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Payroll/adjustments/$id',
        data: {'amount': amount, 'reason': reason, 'title': ?title},
      );
    });
  }

  /// `DELETE /Payroll/adjustments/{id}` with the reason. An advance returns to the cash desk; a
  /// line correction puts the counted sum back.
  Future<void> delete(int id, String reason) {
    return guardApi(() async {
      await _dio.delete<JsonObject>(
        '/Payroll/adjustments/$id',
        data: {'reason': reason},
      );
    });
  }

  /// `POST /Payroll/{id}/carry-debt`: a negative sum moves to the next month.
  Future<void> carryDebt(int id, String reason) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Payroll/$id/carry-debt',
        data: {'reason': reason},
      );
    });
  }
}
