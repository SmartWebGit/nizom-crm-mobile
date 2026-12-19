import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// What was typed in the search box above the employees.
class EmployeesSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final employeesSearchProvider =
    NotifierProvider.autoDispose<EmployeesSearch, String>(EmployeesSearch.new);

/// The chips above the employees, as the web's filters: role, status, gender. `null` = all.
final employeesRoleProvider =
    NotifierProvider.autoDispose<FilterValue<Role>, Role?>(FilterValue.new);
final employeesStatusProvider =
    NotifierProvider.autoDispose<FilterValue<GroupStatus>, GroupStatus?>(
      FilterValue.new,
    );
final employeesGenderProvider =
    NotifierProvider.autoDispose<FilterValue<Gender>, Gender?>(FilterValue.new);

/// The branch's employees page by page; reloads from page 1 when the search, a chip or a
/// SuperAdmin's branch changes.
class EmployeesNotifier extends PagedNotifier<Employee> {
  @override
  Future<PagedState<Employee>> build() {
    ref
      ..watch(employeesSearchProvider)
      ..watch(employeesRoleProvider)
      ..watch(employeesStatusProvider)
      ..watch(employeesGenderProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<Employee>> fetchPage(int pageNumber, int pageSize) {
    return ref
        .read(employeesRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          search: ref.read(employeesSearchProvider),
          centerId: ref.read(centerIdFilterProvider),
          role: ref.read(employeesRoleProvider),
          status: ref.read(employeesStatusProvider),
          gender: ref.read(employeesGenderProvider),
        );
  }
}

final employeesProvider =
    AsyncNotifierProvider.autoDispose<EmployeesNotifier, PagedState<Employee>>(
      EmployeesNotifier.new,
    );

/// One employee's card.
final employeeDetailProvider = FutureProvider.autoDispose.family<Employee, int>(
  (ref, id) => ref.watch(employeesRepositoryProvider).getById(id),
);

/// The Excel file of the employees on screen: the same search and chips, every page.
final exportEmployeesProvider = Provider<Future<ExcelFile> Function()>(
  (ref) =>
      () => ref
          .read(employeesRepositoryProvider)
          .exportEmployees(
            search: ref.read(employeesSearchProvider),
            centerId: ref.read(centerIdFilterProvider),
            role: ref.read(employeesRoleProvider),
            status: ref.read(employeesStatusProvider),
            gender: ref.read(employeesGenderProvider),
          ),
);
