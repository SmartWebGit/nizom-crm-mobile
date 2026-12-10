import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_wallet_card.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_due_section.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The student's wallet: the balance, what to pay for each group and until when (debts of past
/// months first), and the latest operations with "All operations". Opened from the wallet on the
/// home, from the cabinet and from a money notification.
class StudentWalletScreen extends ConsumerWidget {
  const StudentWalletScreen({super.key});

  Future<void> _refresh(WidgetRef ref, int id) async {
    ref.invalidate(studentWalletAccountProvider(id));
    ref.invalidate(studentPaymentSummaryProvider(id));
    try {
      final _ = await ref.refresh(walletRecentLogsProvider.future);
    } on Object {
      // Each block shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = ref.watch(selfStudentIdProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.studentWalletTitle),
      ),
      body: id == null
          ? EmptyState(message: l10n.walletHistoryEmpty)
          : RefreshIndicator(
              onRefresh: () => _refresh(ref, id),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.screenPadding,
                children: [
                  AsyncBlock<
                    ({
                      StudentWalletAccount? wallet,
                      StudentPaymentSummary payment,
                    })
                  >(
                    value: ref.watch(studentWalletBlockProvider(id)),
                    onRetry: () {
                      ref.invalidate(studentWalletAccountProvider(id));
                      ref.invalidate(studentPaymentSummaryProvider(id));
                    },
                    loading: const ProfileBlockSkeleton(lines: 4),
                    data: (block) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StudentWalletCard(
                          wallet: block.wallet,
                          payment: block.payment,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        StudentDueSection(
                          wallet: block.wallet,
                          payment: block.payment,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  SectionDivider(label: l10n.walletRecentOperations),
                  AsyncBlock<List<WalletLog>>(
                    value: ref.watch(walletRecentLogsProvider),
                    onRetry: () => ref.invalidate(walletRecentLogsProvider),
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
                            onTap: () => showWalletLogSheet(context, log),
                          ),
                        ],
                        if (logs.length >= walletRecentLogsShown) ...[
                          const SizedBox(height: AppSpacing.s3),
                          AppButton(
                            label: l10n.walletAllOperations,
                            variant: AppButtonVariant.outline,
                            size: AppButtonSize.medium,
                            onPressed: () =>
                                context.push(AppRoutes.walletHistory),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
