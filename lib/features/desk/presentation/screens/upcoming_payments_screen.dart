import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/upcoming_person_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonRow = UpcomingPayment.fromJson(const {
  'fullName': 'Student Full Name',
  'groupName': 'English Intermediate B1',
  'amount': 450,
});

/// "Due this week" (from the staff home): every month to pay in the next 7 days, the nearest
/// first, page by page; whom to remind before it turns into a debt.
class UpcomingPaymentsScreen extends ConsumerWidget {
  const UpcomingPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final head = ref.watch(deskUpcomingProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.deskUpcomingSection),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (head != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: Text(
                l10n.deskUpcomingSummary(
                  head.page.totalRecords,
                  formatTjs(head.totalAmount),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Expanded(
            child: PagedListView<UpcomingPayment>(
              value: ref.watch(upcomingPaymentsProvider),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.deskNoUpcoming,
              placeholder: _skeletonRow,
              onRefresh: () {
                ref.invalidate(deskUpcomingProvider);
                return ref.refresh(upcomingPaymentsProvider.future);
              },
              onLoadMore: () =>
                  ref.read(upcomingPaymentsProvider.notifier).loadMore(),
              itemBuilder: (context, payment) =>
                  UpcomingPersonRow(payment: payment),
            ),
          ),
        ],
      ),
    );
  }
}
