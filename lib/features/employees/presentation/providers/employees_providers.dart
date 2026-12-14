import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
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

/// The branch's employees page by page; reloads from page 1 when the search or a SuperAdmin's
/// branch changes.
class EmployeesNotifier extends PagedNotifier<Employee> {
  @override
  Future<PagedState<Employee>> build() {
    ref
      ..watch(employeesSearchProvider)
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
