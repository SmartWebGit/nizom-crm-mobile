import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';

/// Whether a step of a person's month is on its way to the server. The row of the month, the button
/// under the card and its "⋯" look at the same flag, so a sum that is being counted again is not
/// approved with the next button.
final salaryStepBusyProvider = NotifierProvider.autoDispose
    .family<SalaryStepBusy, bool, SalaryPersonMonth>(SalaryStepBusy.new);

class SalaryStepBusy extends Notifier<bool> {
  SalaryStepBusy(this.person);

  final SalaryPersonMonth person;

  @override
  bool build() => false;

  /// Runs [request] unless another step of this month is still on its way. The flag stays up until
  /// the card ([recordId]) or else the month's list is read again: the sum on screen is the old one
  /// till then. [request] shows its own error.
  Future<void> run(Future<void> Function() request, {int? recordId}) async {
    if (!ref.mounted || state) return;
    // The screen may be left meanwhile: the flag outlives it, for the one opened next.
    final link = ref.keepAlive();
    state = true;
    try {
      await request();
      final sums = recordId == null
          ? salaryCloseProvider
          : payrollRecordProvider(recordId);
      if (ref.read(sums.exists)) await ref.read(sums.future);
    } on Object {
      // The card and the list say themselves that they did not load.
    } finally {
      state = false;
      link.close();
    }
  }
}
