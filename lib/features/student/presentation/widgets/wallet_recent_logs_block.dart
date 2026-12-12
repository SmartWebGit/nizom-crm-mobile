import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The newest operations of one student's wallet, a row opening the operation with its receipt,
/// and "All operations" once there may be more. Shared by the student's wallet and the staff's
/// card of a student.
class WalletRecentLogsBlock extends ConsumerWidget {
  const WalletRecentLogsBlock({
    super.key,
    required this.studentId,
    required this.onShowAll,
  });

  final int studentId;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncBlock<List<WalletLog>>(
      value: ref.watch(walletRecentLogsProvider(studentId)),
      onRetry: () => ref.invalidate(walletRecentLogsProvider(studentId)),
      isEmpty: (logs) => logs.isEmpty,
      emptyMessage: l10n.walletHistoryEmpty,
      emptyIcon: LucideIcons.history,
      loading: const SkeletonTileList(),
      data: (logs) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, log) in logs.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            WalletLogRow(
              log: log,
              onTap: () =>
                  showWalletLogSheet(context, log, studentId: studentId),
            ),
          ],
          if (logs.length >= walletRecentLogsShown) ...[
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: l10n.walletAllOperations,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: onShowAll,
            ),
          ],
        ],
      ),
    );
  }
}
