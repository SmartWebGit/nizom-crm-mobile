import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// A mentor's past days where nobody marked a lesson as held: they are not paid for. The button
/// opens those lessons of the month; what is marked there comes back into the timesheet.
class TimesheetUnmarkedNotice extends ConsumerWidget {
  const TimesheetUnmarkedNotice({
    super.key,
    required this.month,
    required this.person,
  });

  final TimesheetMonth month;
  final TimesheetPerson person;

  Future<void> _openLessons(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(timesheetActionsProvider);
    await context.push(
      AppRoutes.unmarkedLessonsOf(
        mentorId: person.id,
        month: month.month,
        year: month.year,
      ),
    );
    actions.reload();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    return AppNotice(
      title: l10n.timesheetUnmarkedDays(person.unmarkedDays),
      message: l10n.timesheetUnmarkedHint,
      icon: LucideIcons.triangleAlert,
      tone: AppTone.warning,
      actionLabel: l10n.timesheetUnmarkedOpen,
      onAction:
          !person.isPayrollLocked &&
              role != null &&
              canAccessPath(role, AppRoutes.unmarkedLessons)
          ? () => _openLessons(context, ref)
          : null,
    );
  }
}
