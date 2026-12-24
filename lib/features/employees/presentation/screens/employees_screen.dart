import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employees_providers.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_form_sheet.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_list_row.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employees_filters_bar.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonEmployee = Employee.fromJson(const {
  'fullName': 'Employee Full Name',
  'role': 'Admin',
});

/// "Employees" of the branch (from "More"): a search by name or phone, the
/// web's chips (role, status, gender) and a row per employee with
/// the role under the name; a row opens the card, "+" adds an employee of a role below one's own.
class EmployeesScreen extends ConsumerWidget {
  const EmployeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final page = ref.watch(employeesProvider);
    final total = page.shownTotal;
    final mayCreate =
        can(role, AppAction.employeesCreate) &&
        EmployeeRoles.below(role).isNotEmpty;

    return AppListScreen(
      title: l10n.employeesTitle,
      subtitle: total == null ? null : l10n.employeesCount(total),
      actions: [
        if (can(role, AppAction.employeesExport))
          ExcelShareButton(load: ref.read(exportEmployeesProvider)),
      ],
      onAdd: mayCreate ? () => EmployeeFormSheet.create(context) : null,
      addTooltip: l10n.employeeCreateTitle,
      filters: const EmployeesFiltersBar(),
      list: PagedListView<Employee>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.employeesEmpty,
        placeholder: _skeletonEmployee,
        onRefresh: () => ref.refresh(employeesProvider.future),
        onLoadMore: () => ref.read(employeesProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, employee) => EmployeeListRow(
          employee: employee,
          skeleton: identical(employee, _skeletonEmployee),
        ),
      ),
    );
  }
}
