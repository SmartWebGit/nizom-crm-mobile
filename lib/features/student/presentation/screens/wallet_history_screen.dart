import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
const _skeletonLog = WalletLog(
  id: 0,
  amount: 300,
  operation: WalletOperation.monthlyCharge,
  isReversed: false,
  note: 'English Intermediate B1, 12.2026',
);

/// The student's wallet history page by page, newest first: top-ups, monthly payments, discounts
/// and cancellations (`StudentAccounts/student/{id}/logs`). Opened by "All operations" of the
/// wallet; a row opens the operation with its receipt.
class WalletHistoryScreen extends ConsumerWidget {
  const WalletHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.walletHistoryTitle),
      ),
      body: PagedListView<WalletLog>(
        value: ref.watch(walletHistoryProvider),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.s3,
          AppSpacing.screenH,
          AppSpacing.s5,
        ),
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.walletHistoryEmpty,
        placeholder: _skeletonLog,
        onRefresh: () => ref.refresh(walletHistoryProvider.future),
        onLoadMore: () => ref.read(walletHistoryProvider.notifier).loadMore(),
        itemBuilder: (context, log) => WalletLogRow(
          log: log,
          onTap: () => showWalletLogSheet(context, log),
        ),
      ),
    );
  }
}
