import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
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

  Future<void> create({
    required int centerId,
    required String fullName,
    required String phoneNumber,
    required int age,
    String parentPhoneNumber = '',
    int? courseId,
    PreferredTime? preferredTime,
    String notes = '',
  }) async {
    await _ref
        .read(candidatesRepositoryProvider)
        .create(
          centerId: centerId,
          fullName: fullName,
          phoneNumber: phoneNumber,
          age: age,
          parentPhoneNumber: parentPhoneNumber,
          courseId: courseId,
          preferredTime: preferredTime,
          notes: notes,
        );
    _reload();
  }

  void _reload() => _ref
    ..invalidate(candidatesProvider)
    ..invalidate(deskNewCandidatesProvider);
}
