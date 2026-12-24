import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The way from an employee's card to their timesheet: the schedule is set there, next to the days
/// it counts. Only for those who keep the timesheet, and only where it has a row for this person:
/// it lists the employees of the chosen branch and no SuperAdmin.
class EmployeeTimesheetTile extends ConsumerWidget {
  const EmployeeTimesheetTile({super.key, required this.employee});

  final Employee employee;

  bool _isListed(WidgetRef ref) {
    if (employee.role == Role.superAdmin) return false;
    // A SuperAdmin picks a branch first; everyone else sees only their own.
    if (ref.watch(timesheetNeedsBranchProvider)) return false;
    final chosen = ref.watch(effectiveCenterIdProvider);
    final own = employee.centerId;
    return chosen == null || own == null || chosen == own;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!can(ref.watch(currentRoleProvider), AppAction.timesheetView) ||
        !_isListed(ref)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: AppTile(
        leading: const ProfileIconTile(icon: LucideIcons.calendarClock),
        title: l10n.timesheetTitle,
        subtitle: l10n.employeeTimesheetHint,
        onTap: () => context.push(
          AppRoutes.timesheetPerson(mentor: false, id: employee.id),
        ),
      ),
    );
  }
}
