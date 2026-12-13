import 'package:nizom_crm_mobile/features/students/domain/top_up_amount.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The hint under a money field for [problem]; [tooLarge] says what the limit is for this form
/// (a top-up's limit, the wallet's balance, a manual line's limit). `null` when the sum is fine.
String? amountProblemMessage(
  AppLocalizations l10n,
  TopUpAmountProblem? problem, {
  required String Function() tooLarge,
}) => switch (problem) {
  null => null,
  TopUpAmountProblem.empty => l10n.topUpAmountEmpty,
  TopUpAmountProblem.notANumber => l10n.topUpAmountInvalid,
  TopUpAmountProblem.notPositive => l10n.topUpAmountNotPositive,
  TopUpAmountProblem.tooManyDecimals => l10n.topUpAmountDecimals,
  TopUpAmountProblem.tooLarge => tooLarge(),
};
