import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_due_section.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_wallet_hero.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_recent_logs_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The student's wallet: the balance, what to pay for each group and until when (debts of past
/// months first), and the latest operations with "All operations". Opened from the wallet on the
/// home, from the profile and from a money notification.
class StudentWalletScreen extends ConsumerWidget {
  const StudentWalletScreen({super.key});

  Future<void> _refresh(WidgetRef ref, int id) async {
    ref.invalidate(studentWalletAccountProvider(id));
    ref.invalidate(studentPaymentSummaryProvider(id));
    try {
      final _ = await ref.refresh(walletRecentLogsProvider(id).future);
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
          : AppRefresh(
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
                        StudentWalletHero(
                          wallet: block.wallet,
                          payment: block.payment,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        StudentDueSection(payment: block.payment),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  SectionDivider(label: l10n.walletRecentOperations),
                  WalletRecentLogsBlock(
                    studentId: id,
                    onShowAll: () => context.push(AppRoutes.walletHistory),
                  ),
                ],
              ),
            ),
    );
  }
}
