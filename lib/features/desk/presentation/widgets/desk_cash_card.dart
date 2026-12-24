import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_figure.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// "Till today": money in and out of the branch today, each with yesterday's beside it for scale,
/// and the difference for those who see salaries (an Admin gets no `netBalance`). A tap opens the
/// till of the day with every line behind the sums.
class DeskCashCard extends StatelessWidget {
  const DeskCashCard({super.key, required this.cash});

  final CashToday cash;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final today = cash.today;
    final before = cash.yesterday;
    final net = today.netBalance;

    String? yesterday(num? value) =>
        value == null ? null : l10n.deskYesterday(formatTjs(value));

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      onTap: () => context.push(AppRoutes.financeDay),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.deskCashTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DeskFigure(
                  label: l10n.deskCashIncome,
                  value: formatTjs(today.income),
                  hint: yesterday(before?.income),
                  color: today.income > 0 ? colors.successText : null,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: DeskFigure(
                  label: l10n.deskCashExpense,
                  value: formatTjs(today.expense),
                  hint: yesterday(before?.expense),
                ),
              ),
              if (net != null) ...[
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: DeskFigure(
                    label: l10n.deskCashNet,
                    value: formatTjs(net),
                    hint: yesterday(before?.netBalance),
                    color: net < 0
                        ? colors.errorText
                        : net > 0
                        ? colors.successText
                        : null,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
