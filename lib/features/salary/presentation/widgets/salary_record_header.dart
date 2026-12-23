import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Whose pay it is and for which month, with the status. A tap opens the person's card, where the
/// contract is.
class SalaryRecordHeader extends ConsumerWidget {
  const SalaryRecordHeader({super.key, required this.record});

  final PayrollRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final card = switch ((record.mentorId, record.employeeUserId)) {
      (final id?, _) => AppRoutes.mentorCard(id),
      (null, final id?) => AppRoutes.employeeCard(id),
      (null, null) => null,
    };
    final role = ref.watch(currentRoleProvider);
    final opens = card != null && role != null && canAccessPath(role, card);
    return AppTile(
      title: record.fullName,
      titleMaxLines: 2,
      subtitle: [
        record.isMentor ? l10n.salaryRoleMentor : l10n.salaryRoleEmployee,
        formatMonthYear(l10n, record.month, record.year),
        ?record.centerName,
      ].join(' · '),
      leading: UserAvatar(
        name: record.fullName,
        imageUrl: record.imageUrl,
        id: record.mentorId ?? record.employeeUserId,
      ),
      bottom: Align(
        alignment: AlignmentDirectional.centerStart,
        child: StatusBadge(
          label: record.status.label(l10n),
          tone: record.status.tone,
        ),
      ),
      onTap: opens ? () => context.push(card) : null,
    );
  }
}
