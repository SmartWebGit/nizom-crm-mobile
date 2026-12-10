import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';

/// Whether the student has nothing to bring: every sum due is still ahead (none overdue, no debt of
/// past months) and the wallet already holds it, so the server charges it on the due date by itself.
/// Nothing due is trivially covered. Without an active wallet (the server charges only an active
/// one), or with anything overdue, the student does have to pay.
bool walletCoversDue(
  StudentWalletAccount? wallet,
  StudentPaymentSummary payment,
) =>
    payment.totalDue <= 0 ||
    (wallet != null &&
        wallet.isActive &&
        !payment.isOverdue &&
        payment.previousDebt <= 0 &&
        wallet.balance >= payment.totalDue);
