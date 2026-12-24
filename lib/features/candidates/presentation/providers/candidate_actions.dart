import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';

final candidateActionsProvider = Provider<CandidateActions>(
  CandidateActions.new,
);

/// What the staff change on applications. The sheets call this; the list and the home's block
/// reload here, in one place.
class CandidateActions {
  CandidateActions(this._ref);

  final Ref _ref;

  Future<void> setStatus(int id, CandidateStatus status) async {
    await _ref.read(candidatesRepositoryProvider).setStatus(id, status);
    _reload();
  }

  Future<void> create(CandidateForm form, {required int centerId}) async {
    await _ref
        .read(candidatesRepositoryProvider)
        .create(form, centerId: centerId);
    _reload();
  }

  void _reload() => _ref
    ..invalidate(candidatesProvider)
    ..invalidate(deskNewCandidatesProvider);
}
