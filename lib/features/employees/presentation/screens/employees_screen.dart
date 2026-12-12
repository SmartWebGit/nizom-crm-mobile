import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonEmployee = Employee.fromJson(const {
  'fullName': 'Employee Full Name',
  'role': 'Admin',
});

/// "Employees" of the branch (from "More"): a search by name or phone and a row per employee with
/// the role under the name; a row opens the card, "+" adds an employee of a role below one's own.
class EmployeesScreen extends ConsumerWidget {
  const EmployeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final role = ref.watch(currentRoleProvider);
    final page = ref.watch(employeesProvider);
    final total = page.isLoading ? null : page.value?.totalRecords;
    final mayCreate =
        can(role, AppAction.employeesCreate) &&
        EmployeeRoles.below(role).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.employeesTitle),
            if (total != null)
              Text(
                l10n.employeesCount(total),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (mayCreate)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.employeeCreateTitle,
                onPressed: () => EmployeeFormSheet.create(context),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: SearchField(
              hint: l10n.mentorsSearchHint,
              onChanged: ref.read(employeesSearchProvider.notifier).set,
            ),
          ),
          Expanded(
            child: PagedListView<Employee>(
              value: page,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.employeesEmpty,
              placeholder: _skeletonEmployee,
              onRefresh: () => ref.refresh(employeesProvider.future),
              onLoadMore: () => ref.read(employeesProvider.notifier).loadMore(),
              itemBuilder: (context, employee) => EmployeeListRow(
                employee: employee,
                skeleton: identical(employee, _skeletonEmployee),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
