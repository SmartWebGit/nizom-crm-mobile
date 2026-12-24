import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/file_download.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_form.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final employeesRepositoryProvider = Provider<EmployeesRepository>(
  (ref) => EmployeesRepository(ref.watch(dioProvider)),
);

/// `/api/Employees` (`nizom-docs/api/users-employees.md`). Roles: SuperAdmin, Manager, Admin.
class EmployeesRepository {
  EmployeesRepository(this._dio);

  final Dio _dio;

  /// `GET /Employees`: a page of the branch's employees (a SuperAdmin sees every branch, or the
  /// picked [centerId]); a Manager and an Admin never see a SuperAdmin.
  Future<PaginatedResponse<Employee>> getPage({
    required int pageNumber,
    required int pageSize,
    String search = '',
    int? centerId,
    Role? role,
    GroupStatus? status,
    Gender? gender,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Employees',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._query(
            search: search,
            centerId: centerId,
            role: role,
            status: status,
            gender: gender,
          ),
        },
      );
      return response.page(Employee.fromJson);
    });
  }

  /// The filter of the list, the same for the page and for the Excel file.
  static Map<String, Object> _query({
    required String search,
    required int? centerId,
    required Role? role,
    required GroupStatus? status,
    required Gender? gender,
  }) => {
    if (search.isNotEmpty) 'search': personSearchText(search),
    'centerId': ?centerId,
    if (role != null) 'role': EmployeeRoles.apiValue(role),
    'activeStatus': ?status?.value,
    'gender': ?gender?.value,
  };

  /// `POST /api/Export/employees`: every employee the list shows with the same search and chips
  /// (Admin, Manager, SuperAdmin).
  Future<ExcelFile> exportEmployees({
    String search = '',
    int? centerId,
    Role? role,
    GroupStatus? status,
    Gender? gender,
  }) => downloadExcel(
    _dio,
    '/Export/employees',
    body: {
      'filter': _query(
        search: search,
        centerId: centerId,
        role: role,
        status: status,
        gender: gender,
      ),
      'columns': const <String>[],
    },
    fallbackName: 'employees.xlsx',
  );

  /// `GET /Employees/{id}`; another branch's employee is a 404.
  Future<Employee> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Employees/$id');
      return response.dataObject(Employee.fromJson, missing: _notFound);
    });
  }

  /// `POST /Employees` (form-data): a new employee with a login; the password goes to them by SMS.
  /// Admin and Manager always add to their own branch, a SuperAdmin names it in [centerId].
  Future<void> create(EmployeeForm form, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Employees',
        data: FormData()..fields.addAll(form.toFields(centerId: centerId)),
      );
    });
  }

  /// `PUT /Employees` (form-data): changes what [form] carries; the server keeps the rest.
  Future<void> update(int id, EmployeeForm form, {Role? previousRole}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Employees',
        data: FormData()
          ..fields.addAll(form.toFields(id: id, previousRole: previousRole)),
      );
    });
  }

  /// `PUT /Employees` with a new photo (`Image`): the rest stays as it is.
  Future<void> updatePhoto(
    int id,
    List<int> bytes,
    String fileName, {
    required String? address,
  }) => _updateFile(id, 'Image', bytes, fileName, address: address);

  /// `PUT /Employees` with a new document (`Document`: pdf, Word, Excel or a picture, up to
  /// 50 MB): the old file is replaced, the rest stays as it is.
  Future<void> updateDocument(
    int id,
    List<int> bytes,
    String fileName, {
    required String? address,
  }) => _updateFile(id, 'Document', bytes, fileName, address: address);

  /// One new file of an employee. The server takes a form without `Address` for an empty address
  /// and wipes the old one (the other fields it keeps), so the present [address] goes along.
  Future<void> _updateFile(
    int id,
    String field,
    List<int> bytes,
    String fileName, {
    required String? address,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Employees',
        data: FormData.fromMap({
          'Id': id,
          'Address': address ?? '',
          field: MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// The bytes of the document at [path] ([Employee.documentPath]): the API has no route of its own
  /// for an employee's file, so it is read by its stored address.
  Future<Uint8List> document(String path) =>
      downloadBytes(_dio, Env.fileUrl(path)!);

  /// `DELETE /Employees/{id}`: closes the login and removes the employee; one cannot delete
  /// oneself or a senior.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Employees/$id');
    });
  }

  /// An employee the API did not send: as the 404 it answers for another branch's employee.
  static const _notFound = ApiException(
    kind: ApiErrorKind.notFound,
    statusCode: 404,
  );
}
