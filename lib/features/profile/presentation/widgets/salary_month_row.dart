import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One salary month: the month, when it was paid, the sum (800) and the status badge.
class SalaryMonthRow extends StatelessWidget {
  const SalaryMonthRow({
    super.key,
    required this.item,
    required this.showCenter,
    required this.label,
    required this.tone,
    this.onTap,
  });

  final MentorSalaryItem item;
  final bool showCenter;
  final String label;
  final StatusTone tone;

  /// Opens the payslip; `null` for months that have none yet (draft, calculated).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtitle = [
      if (showCenter && item.centerName != null) item.centerName!,
      if (item.paidDate != null) l10n.salaryPaidOn(formatDate(item.paidDate)),
    ].join(' · ');
    final period = formatMonthYear(l10n, item.month, item.year);

    return AppTile(
      onTap: onTap,
      showChevron: false,
      title: period,
      subtitle: subtitle.isEmpty ? null : subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatTjs(item.amount),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: AppSpacing.s2),
          StatusBadge(label: label, tone: tone),
        ],
      ),
    );
  }
}
