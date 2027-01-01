import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_form.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employees_providers.dart';

final employeeActionsProvider = Provider<EmployeeActions>(EmployeeActions.new);

/// What the staff do with an employee: add, change, change the photo, give a document, delete. After
/// each, what shows the employee reloads here, in one place.
class EmployeeActions {
  EmployeeActions(this._ref);

  final Ref _ref;

  EmployeesRepository get _repository => _ref.read(employeesRepositoryProvider);

  Future<void> create(EmployeeForm form, {int? centerId}) async {
    await _repository.create(form, centerId: centerId);
    _ref.invalidate(employeesProvider);
  }

  Future<void> update(int id, EmployeeForm form, {Role? previousRole}) async {
    await _repository.update(id, form, previousRole: previousRole);
    _reload(id);
  }

  Future<void> updatePhoto(
    Employee employee,
    List<int> bytes,
    String fileName,
  ) async {
    await _repository.updatePhoto(
      employee.id,
      bytes,
      fileName,
      address: employee.address,
    );
    _reload(employee.id);
  }

  Future<void> updateDocument(
    Employee employee,
    List<int> bytes,
    String fileName,
  ) async {
    await _repository.updateDocument(
      employee.id,
      bytes,
      fileName,
      address: employee.address,
    );
    _reload(employee.id);
  }

  /// The employee's document file (`GET /Employees/document/{id}`), to show or share.
  Future<Uint8List> document(int id) => _repository.document(id);

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _ref.invalidate(employeesProvider);
  }

  void _reload(int id) => _ref
    ..invalidate(employeeDetailProvider(id))
    ..invalidate(employeesProvider);
}
