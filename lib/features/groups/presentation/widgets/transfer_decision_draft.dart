import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';

/// What a manager types into a transfer: "don't charge for the lessons passed", an own sum and
/// the reason. The sum goes to the preview once the typing pauses, not on every key.
class TransferDecisionDraft {
  TransferDecisionDraft({required this.onSettled});

  /// The typed sum settled: the preview is to be read with it.
  final VoidCallback onSettled;

  static const reasonMinLength = 5;
  static const amountPause = Duration(milliseconds: 500);

  bool waive = false;
  final amount = TextEditingController();
  final reason = TextEditingController();
  Timer? _pause;

  /// The sum the preview is read with; `null` = as calculated.
  num? settledAmount;

  bool get hasAmount => amount.text.trim().isNotEmpty;

  String get trimmedReason => reason.text.trim();

  /// A decision needs a reason.
  bool get needsReason => waive || hasAmount;

  bool get reasonValid => trimmedReason.length >= reasonMinLength;

  bool isTooLarge(num? max) {
    final typed = parseAmountInput(amount.text);
    return typed != null && max != null && typed > max;
  }

  /// The preview on screen is the one for what is typed.
  bool get amountSettled => hasAmount
      ? settledAmount != null && settledAmount == parseAmountInput(amount.text)
      : settledAmount == null;

  /// Call on every edit of the sum; [max] is read when the pause ends.
  void amountChanged(num? Function() max) {
    _pause?.cancel();
    settledAmount = null;
    _pause = Timer(amountPause, () {
      final typed = parseAmountInput(amount.text);
      if (typed == null || isTooLarge(max())) return;
      settledAmount = typed;
      onSettled();
    });
  }

  void clear() {
    _pause?.cancel();
    waive = false;
    amount.clear();
    reason.clear();
    settledAmount = null;
  }

  /// For the "leave without saving?" question.
  List<Object?> get values => [waive, amount.text, reason.text];

  void dispose() {
    _pause?.cancel();
    amount.dispose();
    reason.dispose();
  }
}
