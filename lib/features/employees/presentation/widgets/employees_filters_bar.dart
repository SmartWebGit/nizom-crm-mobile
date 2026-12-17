import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employees_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The search and the chips above the employees, as the web's filters: role, status, gender.
class EmployeesFiltersBar extends ConsumerWidget {
  const EmployeesFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(employeesRoleProvider);
    final status = ref.watch(employeesStatusProvider);
    final gender = ref.watch(employeesGenderProvider);
    final isSet = role != null || status != null || gender != null;

    return AppFilterBar(
      searchHint: l10n.mentorsSearchHint,
      onSearch: ref.read(employeesSearchProvider.notifier).set,
      onReset: isSet
          ? () {
              ref.read(employeesRoleProvider.notifier).set(null);
              ref.read(employeesStatusProvider.notifier).set(null);
              ref.read(employeesGenderProvider.notifier).set(null);
            }
          : null,
      chips: [
        FilterOptionChip<Role>(
          title: l10n.filterRole,
          value: role,
          options: [
            for (final value in EmployeeRoles.all)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(employeesRoleProvider.notifier).set,
        ),
        FilterOptionChip<GroupStatus>(
          title: l10n.filterStatus,
          value: status,
          options: [
            for (final value in GroupStatus.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(employeesStatusProvider.notifier).set,
        ),
        FilterOptionChip<Gender>(
          title: l10n.filterGender,
          value: gender,
          options: [
            for (final value in Gender.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(employeesGenderProvider.notifier).set,
        ),
      ],
    );
  }
}
