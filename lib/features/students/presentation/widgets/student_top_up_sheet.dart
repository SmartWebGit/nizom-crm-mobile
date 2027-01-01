import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/top_up_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Accept a payment" when only the student is known (a debtor's row, the picker on the home): the
/// wallet and what is left to pay load here, then the form ([TopUpSheet]) takes the place of the
/// skeleton. A student without an active wallet gets a plate instead: there is nothing to put the
/// money on.
class StudentTopUpSheet extends ConsumerWidget {
  const StudentTopUpSheet({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final int studentId;
  final String studentName;

  static Future<bool> show(
    BuildContext context, {
    required int studentId,
    required String studentName,
  }) async {
    final done = await showAppSheet<bool>(
      context,
      // The form inside must not be dragged away while the money is on its way.
      guarded: true,
      builder: (_) =>
          StudentTopUpSheet(studentId: studentId, studentName: studentName),
    );
    return done ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final block = ref.watch(studentWalletBlockProvider(studentId));
    final loaded = block.value;
    final wallet = loaded?.wallet;
    if (loaded != null &&
        wallet != null &&
        wallet.isActive &&
        wallet.accountCode.isNotEmpty) {
      return TopUpSheet(
        studentId: studentId,
        studentName: studentName,
        accountCode: wallet.accountCode,
        totalDue: loaded.payment.totalDue,
        walletBalance: wallet.balance,
      );
    }

    final error = block.error;
    return AppSheetFrame(
      title: l10n.topUpTitle,
      subtitle: studentName,
      child: loaded != null
          ? AppErrorPlate(message: l10n.topUpNoWallet)
          : error != null && !block.isLoading
          ? BlockErrorCard(
              message: errorMessage(l10n, error),
              onRetry: () => ref
                ..invalidate(studentWalletAccountProvider(studentId))
                ..invalidate(studentPaymentSummaryProvider(studentId)),
            )
          : const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonBox(height: AppSizes.buttonLarge),
                SizedBox(height: AppSpacing.s4),
                SkeletonBox(height: AppSizes.buttonLarge),
                SizedBox(height: AppSpacing.s4),
                SkeletonBox(height: AppSizes.buttonLarge),
              ],
            ),
    );
  }
}
