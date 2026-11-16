import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Mentor salary preview card on `/profile` (`GET /api/MyPayroll/records`):
/// shows the latest 3 months formatted as `"Ноябрь 2026"` + `formatTjs` + status badge, with "All"
/// opening `/my-salary`.
class MentorSalaryCard extends StatelessWidget {
  const MentorSalaryCard({
    super.key,
    required this.salaries,
    required this.onShowAll,
  });

  final List<MentorSalaryItem> salaries;
  final VoidCallback onShowAll;

  (String, StatusTone) _statusBadge(AppLocalizations l10n, int status) {
    return switch (status) {
      1 => (l10n.salaryStatusCalculated, StatusTone.info),
      2 => (l10n.salaryStatusApproved, StatusTone.warning),
      3 => (l10n.salaryStatusPaid, StatusTone.success),
      _ => (l10n.salaryStatusDraft, StatusTone.neutral),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final preview = salaries.take(3).toList(growable: false);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.mentorSalaryTitle,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              TextButton(
                onPressed: onShowAll,
                style: TextButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(0, AppSizes.buttonSmall),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s2,
                  ),
                ),
                child: Text(l10n.showAll, maxLines: 1, softWrap: false),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < preview.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.s4),
            _buildRow(l10n, theme, scheme, preview[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme scheme,
    MentorSalaryItem item,
  ) {
    final (label, tone) = _statusBadge(l10n, item.status);
    final period = formatMonthYear(l10n, item.month, item.year);
    final subParts = [
      period,
      if (item.paidDate != null) formatDate(item.paidDate),
    ];

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formatTjs(item.amount), style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                subParts.join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        StatusBadge(label: label, tone: tone),
      ],
    );
  }
}
