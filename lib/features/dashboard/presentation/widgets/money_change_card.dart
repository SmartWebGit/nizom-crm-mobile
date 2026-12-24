import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/growth_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// Income, expense and the difference against the period before, a badge each, and which days that
/// was. Nothing when the period before had no money: there is nothing to compare with.
class MoneyChangeCard extends StatelessWidget {
  const MoneyChangeCard({
    super.key,
    required this.analytics,
    required this.withSalary,
  });

  final ReportAnalytics analytics;

  /// The expense holds salaries, so the difference is told too.
  final bool withSalary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final names = {
      'cashIncome': l10n.financeIncomeTitle,
      'expense': withSalary
          ? l10n.financeExpensesTitle
          : l10n.moneyFlowExpenseNoSalary,
      if (withSalary) 'net': l10n.monthNet,
    };
    final badges = [
      for (final MapEntry(key: figure, value: name) in names.entries)
        if (analytics.card(figure)?.deltaPercent case final delta?)
          GrowthBadge(figure: figure, delta: delta, name: name),
    ];
    final (from, to) = (analytics.previousFrom, analytics.previousTo);
    if (badges.isEmpty || from == null || to == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportsComparedWith(
                '${formatDate(from)} — ${formatDate(to)}',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            Wrap(
              spacing: AppSpacing.s1h,
              runSpacing: AppSpacing.s1h,
              children: badges,
            ),
          ],
        ),
      ),
    );
  }
}
