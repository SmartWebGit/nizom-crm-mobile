import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Data checks" of the month: one badge for all of them, then only the checks that found
/// something, with how many and how much.
class MonthlyChecksBlock extends StatelessWidget {
  const MonthlyChecksBlock({super.key, required this.reconciliation});

  final MonthlyReconciliation reconciliation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final failed = [
      for (final check in reconciliation.checks)
        if (check.failed) check,
    ];
    final (tone, label) = switch (reconciliation.status) {
      MonthlyReportStatus.ok => (AppTone.success, l10n.monthChecksOk),
      MonthlyReportStatus.warning => (AppTone.warning, l10n.monthChecksWarning),
      MonthlyReportStatus.critical => (AppTone.error, l10n.monthChecksCritical),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: l10n.monthChecksTitle),
        const SizedBox(height: AppSpacing.s2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusBadge(
            label: label,
            tone: tone,
            icon: reconciliation.status == MonthlyReportStatus.ok
                ? LucideIcons.circleCheck
                : LucideIcons.triangleAlert,
          ),
        ),
        for (final check in failed) ...[
          const SizedBox(height: AppSpacing.s1h),
          AppTile(
            title: check.keyLabel,
            subtitle: [
              l10n.monthCheckCount(check.count),
              if (check.amount case final amount? when amount != 0)
                formatTjs(amount),
            ].join(' · '),
            subtitleMaxLines: 1,
            titleMaxLines: 2,
            state: check.isCritical ? TileState.problem : TileState.attention,
            leading: AppIconSquare(
              icon: LucideIcons.triangleAlert,
              background: colors
                  .soft(check.isCritical ? AppTone.error : AppTone.warning)
                  .background,
              foreground: colors
                  .soft(check.isCritical ? AppTone.error : AppTone.warning)
                  .foreground,
            ),
          ),
        ],
      ],
    );
  }
}
