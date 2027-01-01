import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/top_up_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/withdraw_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Accept a payment" under the student's wallet, for those who may take money
/// (`finance:transactions:create`, as on the web's student page), and beside it "Give back" while
/// there is money on the wallet. No active wallet: no buttons, there is nothing to put the money
/// on.
class StaffStudentTopUpButton extends ConsumerWidget {
  const StaffStudentTopUpButton({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.wallet,
    required this.payment,
  });

  final int studentId;
  final String studentName;
  final StudentWalletAccount? wallet;
  final StudentPaymentSummary payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = wallet;
    final mayTakeMoney = can(
      ref.watch(currentRoleProvider),
      AppAction.financeTransactionsCreate,
    );
    if (!mayTakeMoney ||
        account == null ||
        !account.isActive ||
        account.accountCode.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: AppButton(
              label: l10n.topUpTitle,
              icon: LucideIcons.plus,
              locked: isReadOnly,
              onPressed: () => TopUpSheet.show(
                context,
                studentId: studentId,
                studentName: studentName,
                accountCode: account.accountCode,
                totalDue: payment.totalDue,
                walletBalance: account.balance,
              ),
            ),
          ),
          if (account.balance > 0) ...[
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              flex: 2,
              child: AppButton(
                label: l10n.withdrawShort,
                variant: AppButtonVariant.outline,
                locked: isReadOnly,
                onPressed: () => WithdrawSheet.show(
                  context,
                  studentId: studentId,
                  studentName: studentName,
                  accountCode: account.accountCode,
                  balance: account.balance,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
