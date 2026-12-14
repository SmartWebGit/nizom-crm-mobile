import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';

final payrollContractsRepositoryProvider = Provider<PayrollContractsRepository>(
  (ref) => PayrollContractsRepository(ref.watch(dioProvider)),
);

/// `/api/PayrollContract` (`nizom-docs/api/payroll-contracts.md`). Roles: SuperAdmin, Manager.
class PayrollContractsRepository {
  PayrollContractsRepository(this._dio);

  final Dio _dio;

  /// `GET /PayrollContract/{mentor|employee}/{id}/history`: every version, the newest first.
  Future<List<PayrollContract>> history(PayrollSubject subject) {
    return guardApi(() async {
      final path = subject.isEmployee
          ? '/PayrollContract/employee/${subject.employeeUserId}/history'
          : '/PayrollContract/mentor/${subject.mentorId}/history';
      final response = await _dio.get<JsonObject>(path);
      return response.dataList(PayrollContract.fromJson);
    });
  }

  /// `POST /PayrollContract`: a new version; the one in force on its first day ends the day before.
  Future<void> create(PayrollSubject subject, PayrollContractForm form) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/PayrollContract',
        data: form.toJson(subject: subject),
      );
    });
  }

  /// `PUT /PayrollContract/{id}`: the version is replaced whole (the person stays).
  Future<void> update(int id, PayrollContractForm form) {
    return guardApi(() async {
      await _dio.put<JsonObject>('/PayrollContract/$id', data: form.toJson());
    });
  }

  /// `DELETE /PayrollContract/{id}`.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/PayrollContract/$id');
    });
  }
}
