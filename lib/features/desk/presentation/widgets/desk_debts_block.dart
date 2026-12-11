import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/debt_person_row.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Debtors of the month" on the staff home: how many people owe and how much in all, the first
/// rows (overdue first, then the bigger debt) and "All debtors".
class DeskDebtsBlock extends StatelessWidget {
  const DeskDebtsBlock({super.key, required this.summary, required this.page});

  final DebtSummary summary;
  final PaginatedResponse<DebtRow> page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.deskDebtsSummary(
            summary.uniqueDebtors,
            formatTjs(summary.totalBalance),
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        for (final row in page.data) ...[
          const SizedBox(height: AppSpacing.s1h),
          DebtPersonRow(row: row),
        ],
        if (page.totalRecords > page.data.length) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.deskAllDebtors(summary.uniqueDebtors),
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: () => context.push(AppRoutes.debtors),
          ),
        ],
      ],
    );
  }
}
