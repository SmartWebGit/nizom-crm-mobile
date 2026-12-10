import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';

/// Whether the student has nothing to bring: every sum due is still ahead (none overdue, no debt of
/// past months) and the wallet already holds it, so the server charges it on the due date by itself.
/// Without a wallet, or with anything overdue, the student does have to pay.
bool walletCoversDue(
  StudentWalletAccount? wallet,
  StudentPaymentSummary payment,
) =>
    wallet != null &&
    !payment.isOverdue &&
    payment.previousDebt <= 0 &&
    wallet.balance >= payment.totalDue;
