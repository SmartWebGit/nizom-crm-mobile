import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/student_debt_write_offs_block.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_due_section.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_recent_logs_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Оплата" of the staff's student card: what to pay by group and month, the forgiven months for
/// those who see them, and the latest operations of the wallet.
class StaffStudentPaymentTab extends ConsumerWidget {
  const StaffStudentPaymentTab({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsyncBlock<
          ({StudentWalletAccount? wallet, StudentPaymentSummary payment})
        >(
          value: ref.watch(studentWalletBlockProvider(studentId)),
          onRetry: () => ref
            ..invalidate(studentWalletAccountProvider(studentId))
            ..invalidate(studentPaymentSummaryProvider(studentId)),
          loading: const SkeletonTileList(itemCount: 2),
          data: (block) =>
              StudentDueSection(payment: block.payment, framed: false),
        ),
        gap,
        if (can(ref.watch(currentRoleProvider), AppAction.debtWriteOffsView))
          StudentDebtWriteOffsBlock(studentId: studentId),
        SectionDivider(label: l10n.walletRecentOperations),
        const SizedBox(height: AppSpacing.s2),
        WalletRecentLogsBlock(
          studentId: studentId,
          onShowAll: () =>
              context.push(AppRoutes.studentWalletHistory(studentId)),
        ),
      ],
    );
  }
}
