import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/data/payroll_contracts_repository.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';

/// A person's contract versions, the newest first.
final payrollContractsProvider = FutureProvider.autoDispose
    .family<List<PayrollContract>, PayrollSubject>(
      (ref, subject) =>
          ref.watch(payrollContractsRepositoryProvider).history(subject),
    );

final payrollContractActionsProvider = Provider<PayrollContractActions>(
  PayrollContractActions.new,
);

/// Add, change and delete a version. Each reloads the person's list, the salary (it is counted by
/// the contract) and, for a teacher, the card and the lists that show "no contract".
class PayrollContractActions {
  PayrollContractActions(this._ref);

  final Ref _ref;

  PayrollContractsRepository get _repository =>
      _ref.read(payrollContractsRepositoryProvider);

  /// The versions a person has, for a form that opens outside of their card. None when they did not
  /// load: the form works without them, and the server refuses an overlap itself.
  Future<List<PayrollContract>> versionsOf(PayrollSubject subject) async {
    try {
      return await _repository.history(subject);
    } on ApiException {
      return const [];
    }
  }

  Future<void> create(PayrollSubject subject, PayrollContractForm form) async {
    await _repository.create(subject, form);
    _reload(subject);
  }

  Future<void> update(
    PayrollSubject subject,
    int id,
    PayrollContractForm form,
  ) async {
    await _repository.update(id, form);
    _reload(subject);
  }

  Future<void> delete(PayrollSubject subject, int id) async {
    await _repository.delete(id);
    _reload(subject);
  }

  void _reload(PayrollSubject subject) {
    _ref.invalidate(payrollContractsProvider(subject));
    reloadSalary(_ref);
    if (subject.mentorId case final id?) {
      _ref.invalidate(mentorDetailProvider(id));
      _ref
        ..invalidate(mentorsProvider)
        ..invalidate(mentorOptionsProvider)
        ..invalidate(activeMentorOptionsProvider);
    }
  }
}
