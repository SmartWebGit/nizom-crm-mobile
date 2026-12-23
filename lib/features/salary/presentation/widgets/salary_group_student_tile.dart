import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// A student of a teacher's group: how much of the month they paid. Quiet by default, as on the
/// web: only a debt is coloured, a paid month is a grey check.
class SalaryGroupStudentTile extends StatelessWidget {
  const SalaryGroupStudentTile({super.key, required this.student, this.onTap});

  final PayrollGroupStudent student;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppTile(
      title: student.name,
      titleMaxLines: 2,
      subtitle: [
        l10n.salaryLineOf(
          formatTjs(student.actualPaid),
          formatTjs(student.expectedAmount),
        ),
        if (!student.isActive) l10n.membershipLeft,
      ].join(' · '),
      leading: UserAvatar(
        name: student.name,
        imageUrl: student.imageUrl,
        id: student.studentId,
      ),
      trailing: student.hasPaid
          ? Icon(
              LucideIcons.check,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
              semanticLabel: PaymentStatus.paid.label(l10n),
            )
          : student.balance > 0
          ? Text(
              '−${formatTjs(student.balance)}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: context.appColors.errorText,
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
