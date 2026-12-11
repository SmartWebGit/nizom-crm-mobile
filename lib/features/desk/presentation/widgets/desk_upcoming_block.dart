import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/upcoming_person_row.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Due this week" on the staff home: whom to remind before the month turns into a debt, with the
/// sum of all of them, the first rows and "All".
class DeskUpcomingBlock extends StatelessWidget {
  const DeskUpcomingBlock({
    super.key,
    required this.totalAmount,
    required this.page,
  });

  final num totalAmount;
  final PaginatedResponse<UpcomingPayment> page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.deskUpcomingSummary(page.totalRecords, formatTjs(totalAmount)),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        for (final payment in page.data) ...[
          const SizedBox(height: AppSpacing.s1h),
          UpcomingPersonRow(payment: payment),
        ],
        if (page.totalRecords > page.data.length) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.deskAllUpcoming(page.totalRecords),
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: () => context.push(AppRoutes.upcomingPayments),
          ),
        ],
      ],
    );
  }
}
