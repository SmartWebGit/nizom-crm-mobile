import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/salary/data/salary_corrections_repository.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_target.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';

/// The branch's usual titles of a line of one's own: suggestions under the field. The form works
/// without them, so a failure is not shown.
final manualLineTitlesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(salaryCorrectionsRepositoryProvider).manualLineTitles(),
);

final salaryCorrectionActionsProvider = Provider<SalaryCorrectionActions>(
  SalaryCorrectionActions.new,
);

/// The code of a line correction whose line is gone: the calculation changed under the open card.
const payrollLineNotFoundCode = 'PAYROLL_LINE_NOT_FOUND';

/// What a manager changes in a counted month by hand. After each the month and the card reload; an
/// advance also moves the cash desk.
class SalaryCorrectionActions {
  SalaryCorrectionActions(this._ref);

  final Ref _ref;

  SalaryCorrectionsRepository get _repository =>
      _ref.read(salaryCorrectionsRepositoryProvider);

  /// A bonus, a fine, an advance or, with a [title] and a signed [amount], a line of one's own.
  Future<void> add({
    required PayrollTarget target,
    required PayrollAdjustmentType type,
    required num amount,
    required String reason,
    String title = '',
  }) => _run(money: type == PayrollAdjustmentType.advance, () {
    final centerId = _ref.read(effectiveCenterIdProvider);
    return type == PayrollAdjustmentType.manualLine
        ? _repository.addManualLine(
            target: target,
            title: title,
            amount: amount,
            reason: reason,
            centerId: centerId,
          )
        : _repository.add(
            target: target,
            type: type,
            amount: amount,
            reason: reason,
            centerId: centerId,
          );
  });

  /// Another sum, reason or title of what was added by hand.
  Future<void> change(
    PayrollAdjustment adjustment, {
    required num amount,
    required String reason,
    String? title,
  }) => _run(
    () => _repository.update(
      adjustment.id,
      amount: amount,
      reason: reason,
      title: title,
    ),
  );

  Future<void> delete(PayrollAdjustment adjustment, String reason) => _run(
    money: adjustment.type == PayrollAdjustmentType.advance,
    () => _repository.delete(adjustment.id, reason),
  );

  /// The final sum of a counted line instead of the server's one.
  Future<void> correctLine(
    int recordId,
    PayrollLine line, {
    required num amount,
    required String reason,
  }) => _run(
    () => switch (line.correctionId) {
      final id? => _repository.update(id, amount: amount, reason: reason),
      null => _repository.correctLine(
        recordId: recordId,
        lineKey: line.key!,
        amount: amount,
        reason: reason,
      ),
    },
  );

  /// "Keep": the calculation moved on, the corrected sum stays. Saving the same sum again tells the
  /// server the change was seen, and the warning goes.
  Future<void> keepLine(PayrollLine line) => _run(
    () => _repository.update(
      line.correctionId!,
      amount: line.amount,
      reason: line.correctionReason ?? '',
    ),
  );

  /// Takes the correction off: the line goes back to the sum the server counts.
  Future<void> revertLine(PayrollLine line, String reason) =>
      _run(() => _repository.delete(line.correctionId!, reason));

  Future<void> carryDebt(int recordId, String reason) =>
      _run(() => _repository.carryDebt(recordId, reason));

  /// A refusal reloads too when it says that the card is out of date: the month was approved or
  /// counted again on another phone.
  Future<void> _run(
    Future<void> Function() request, {
    bool money = false,
  }) async {
    try {
      await request();
    } on ApiException catch (error) {
      if (error.statusCode == 409 || error.code == payrollLineNotFoundCode) {
        reloadSalary(_ref);
      }
      rethrow;
    }
    reloadSalary(_ref, money: money);
  }
}
