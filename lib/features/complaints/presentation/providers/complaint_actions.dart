import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/complaints/data/complaints_repository.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/providers/complaints_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';

final complaintActionsProvider = Provider<ComplaintActions>(
  ComplaintActions.new,
);

/// What the manager does with a complaint. After it the list and the "open complaints" count of
/// the cash control reload, in one place.
class ComplaintActions {
  ComplaintActions(this._ref);

  final Ref _ref;

  Future<void> resolve(int id, String note) async {
    await _ref.read(complaintsRepositoryProvider).resolve(id, note);
    _ref
      ..invalidate(complaintsProvider)
      ..invalidate(cashControlSummaryProvider)
      ..invalidate(deskCashAlertsProvider);
  }
}
