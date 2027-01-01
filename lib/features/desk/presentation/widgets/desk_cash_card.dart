import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_cash_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_rolling_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Cash desk today" on the staff home (DESIGN.md, "Экраны · Главная персонала"):
/// a tactile two-tier card with a wallet tile, an optional delta badge against yesterday,
/// the headline net figure (for Manager/SuperAdmin where salaries are visible), and two soft
/// inset plates for Income and Expense so sums and yesterday's numbers never truncate on 360 dp.
class DeskCashCard extends StatelessWidget {
  const DeskCashCard({super.key, required this.cash});

  final CashToday cash;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final muted = theme.colorScheme.onSurfaceVariant;
    final today = cash.today;
    final before = cash.yesterday;
    final net = today.netBalance;
    final beforeNet = before?.netBalance;
    final delta = (net != null && beforeNet != null && net != beforeNet)
        ? net - beforeNet
        : null;

    String? yesterday(num? value) =>
        value == null ? null : l10n.deskYesterday(formatTjs(value));

    final incomeColor = today.income > 0
        ? colors.successText
        : today.income < 0
        ? colors.errorText
        : null;
    final expenseColor = today.expense > 0 ? colors.errorText : null;
    final netColor = net == null
        ? null
        : net < 0
        ? colors.errorText
        : net > 0
        ? colors.successText
        : null;

    return EdgePressable(
      onTap: () => context.push(AppRoutes.financeDay),
      face: colors.card,
      edge: colors.border,
      border: colors.border,
      borderRadius: AppRadius.lgBorder,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIconSquare(
                  icon: LucideIcons.wallet,
                  background: colors.primarySoft,
                  foreground: colors.primaryText,
                  size: AppIconSquareSize.dense,
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    l10n.deskCashTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: AppSpacing.s1),
                Icon(LucideIcons.chevronRight, size: 18, color: muted),
              ],
            ),
            if (net != null) ...[
              const SizedBox(height: AppSpacing.s3),
              Text(
                l10n.deskCashNet,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.s1 / 2),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: AppRollingText(
                      formatTjs(net),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: netColor,
                      ),
                    ),
                  ),
                  if (delta != null)
                    StatusBadge(
                      label: formatSignedTjs(delta),
                      icon: delta > 0
                          ? LucideIcons.trendingUp
                          : LucideIcons.trendingDown,
                      tone: delta > 0 ? AppTone.success : AppTone.error,
                    ),
                ],
              ),
              if (yesterday(beforeNet) case final hint?) ...[
                const SizedBox(height: AppSpacing.s1 / 2),
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.s3),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: DeskCashPlate(
                      icon: today.income < 0
                          ? LucideIcons.rotateCcw
                          : LucideIcons.arrowDownLeft,
                      iconColor: incomeColor ?? muted,
                      label: l10n.deskCashIncome,
                      value: formatTjs(today.income),
                      valueColor: incomeColor,
                      hint: yesterday(before?.income),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: DeskCashPlate(
                      icon: LucideIcons.arrowUpRight,
                      iconColor: expenseColor ?? muted,
                      label: l10n.deskCashExpense,
                      value: formatTjs(today.expense),
                      valueColor: expenseColor,
                      hint: yesterday(before?.expense),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
