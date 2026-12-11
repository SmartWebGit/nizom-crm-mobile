import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/debt_person_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonRow = DebtRow.fromJson(const {
  'studentName': 'Student Full Name',
  'groupName': 'English Intermediate B1',
  'balance': 450,
});

/// "Debtors" (from the staff home): every unpaid month of this month, overdue first, then the
/// bigger debt, page by page. Under the title how many people owe and how much in all.
class DebtorsScreen extends ConsumerWidget {
  const DebtorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = ref.watch(deskDebtsProvider).value?.summary;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.deskDebtsSection),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: Text(
                l10n.deskDebtsSummary(
                  summary.uniqueDebtors,
                  formatTjs(summary.totalBalance),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Expanded(
            child: PagedListView<DebtRow>(
              value: ref.watch(debtorsProvider),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.deskNoDebts,
              placeholder: _skeletonRow,
              onRefresh: () {
                ref.invalidate(deskDebtsProvider);
                return ref.refresh(debtorsProvider.future);
              },
              onLoadMore: () => ref.read(debtorsProvider.notifier).loadMore(),
              itemBuilder: (context, row) => DebtPersonRow(row: row),
            ),
          ),
        ],
      ),
    );
  }
}
