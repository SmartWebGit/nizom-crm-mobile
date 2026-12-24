import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The way from an employee's card to their timesheet: the schedule is set there, next to the days
/// it counts. Only for those who keep the timesheet; a SuperAdmin picks a branch first.
class EmployeeTimesheetTile extends ConsumerWidget {
  const EmployeeTimesheetTile({super.key, required this.employeeId});

  final int employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible =
        can(ref.watch(currentRoleProvider), AppAction.timesheetView) &&
        !ref.watch(timesheetNeedsBranchProvider);
    if (!visible) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: AppTile(
        leading: const ProfileIconTile(icon: LucideIcons.calendarClock),
        title: l10n.timesheetTitle,
        subtitle: l10n.employeeTimesheetHint,
        onTap: () => context.push(
          AppRoutes.timesheetPerson(mentor: false, id: employeeId),
        ),
      ),
    );
  }
}
