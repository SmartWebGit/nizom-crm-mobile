import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/payslip_hero_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/payslip_line_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The payslip screen once it has loaded: back, month and center, then the payslip itself.
class PayslipBody extends StatelessWidget {
  const PayslipBody({super.key, required this.payslip});

  final Payslip payslip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final subtitle = [l10n.payslipTitle, ?payslip.centerName].join(' · ');

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: context.screenPadding,
      children: [
        Row(
          children: [
            AppIconButton(
              icon: LucideIcons.chevronLeft,
              tooltip: l10n.actionBack,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatMonthYear(l10n, payslip.month, payslip.year),
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: payslip.status.label(l10n),
              tone: payslip.status.tone,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s3),
        PayslipHeroCard(payslip: payslip),
        if (payslip.plannedWorkDays > 0) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.payslipWorkedDays(payslip.workedDays, payslip.plannedWorkDays),
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(
          label: '${l10n.payslipAccrued} · ${formatTjs(payslip.accrualsTotal)}',
        ),
        const SizedBox(height: AppSpacing.s2),
        for (final line in payslip.accruals) ...[
          PayslipLineTile(line: line, deduction: false),
          const SizedBox(height: AppSpacing.s1h),
        ],
        if (payslip.deductions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s3),
          SectionDivider(
            label:
                '${l10n.payslipDeducted} · ${formatTjs(payslip.deductionsTotal)}',
          ),
          const SizedBox(height: AppSpacing.s2),
          for (final line in payslip.deductions) ...[
            PayslipLineTile(line: line, deduction: true),
            const SizedBox(height: AppSpacing.s1h),
          ],
        ],
      ],
    );
  }
}
