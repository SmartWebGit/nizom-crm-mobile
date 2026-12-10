import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_covers_due.dart';

StudentPaymentSummary _due(Map<String, Object?> json) =>
    StudentPaymentSummary.fromJson(json);

const _wallet = StudentWalletAccount(accountCode: '674894', balance: 1000);

void main() {
  test('the balance covers a sum still ahead', () {
    expect(walletCoversDue(_wallet, _due({'totalDue': 800})), isTrue);
    expect(walletCoversDue(_wallet, _due({'totalDue': 1000})), isTrue);
  });

  test('nothing due is covered even without a wallet', () {
    expect(walletCoversDue(null, _due({'totalDue': 0})), isTrue);
  });

  test('not enough money, or no wallet at all', () {
    expect(walletCoversDue(_wallet, _due({'totalDue': 1200})), isFalse);
    expect(walletCoversDue(_wallet, _due({'totalDue': 1000.01})), isFalse);
    expect(walletCoversDue(null, _due({'totalDue': 800})), isFalse);
    const negative = StudentWalletAccount(accountCode: '674894', balance: -50);
    expect(walletCoversDue(negative, _due({'totalDue': 800})), isFalse);
  });

  test('an inactive wallet is not charged by the server', () {
    const inactive = StudentWalletAccount(
      accountCode: '674894',
      balance: 1000,
      isActive: false,
    );
    expect(walletCoversDue(inactive, _due({'totalDue': 800})), isFalse);
  });

  test('an overdue sum or a debt of past months is never covered', () {
    expect(
      walletCoversDue(
        _wallet,
        _due({
          'totalDue': 800,
          'totals': {'isOverdue': true},
        }),
      ),
      isFalse,
    );
    expect(
      walletCoversDue(_wallet, _due({'totalDue': 800, 'previousDebt': 400})),
      isFalse,
    );
  });
}
