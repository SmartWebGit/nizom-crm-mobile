import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/features/clusters/data/cohort_discounts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/groups/data/transfer_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';

final cohortActionsProvider = Provider<CohortActions>(CohortActions.new);

/// What the staff do with a cluster group: create, change, activate and delete it, its subgroups
/// (teachers, classroom, dates) and its students. After each, what shows the group reloads here.
class CohortActions {
  CohortActions(this._ref);

  final Ref _ref;

  CohortsRepository get _repository => _ref.read(cohortsRepositoryProvider);

  Future<void> create(CohortForm form) async {
    await _repository.create(form);
    _reloadLists();
  }

  Future<void> update(int id, CohortEdit edit) async {
    await _repository.update(id, edit);
    _reload(id);
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _reloadLists();
  }

  /// Returns the server's account of the charges, if it sent one.
  Future<String?> activate(int id) async {
    final message = await _repository.activate(id);
    _reload(id);
    _ref.invalidate(cohortStudentsProvider(id));
    return message;
  }

  Future<void> addSubgroup(
    int cohortId,
    SubgroupDraft draft, {
    bool confirmMentorConflict = false,
  }) async {
    await _repository.addSubgroup(
      cohortId,
      draft,
      confirmMentorConflict: confirmMentorConflict,
    );
    _reload(cohortId);
  }

  /// The team first (its first becomes the main teacher), then the name and the classroom.
  Future<void> updateSubgroup(
    int cohortId,
    int subgroupId, {
    required SubgroupEdit edit,
    List<int>? mentorIds,
    bool confirmMentorConflict = false,
  }) async {
    if (mentorIds != null) {
      await _repository.setMentors(
        cohortId,
        subgroupId,
        mentorIds,
        confirmMentorConflict: confirmMentorConflict,
      );
    }
    await _repository.updateSubgroup(
      cohortId,
      subgroupId,
      edit,
      confirmMentorConflict: confirmMentorConflict,
    );
    _reload(cohortId);
  }

  Future<void> deleteSubgroup(int cohortId, int subgroupId) async {
    await _repository.deleteSubgroup(cohortId, subgroupId);
    _reload(cohortId);
  }

  Future<void> setLessonDates(
    int cohortId,
    int subgroupId, {
    required Set<DateTime> dates,
    required TimeOfDay start,
    required TimeOfDay end,
    bool confirmMentorConflict = false,
  }) async {
    await _repository.setLessonDates(
      cohortId,
      subgroupId,
      dates: dates,
      start: start,
      end: end,
      confirmMentorConflict: confirmMentorConflict,
    );
    _reload(cohortId);
    _ref.invalidate(subgroupScheduleProvider((cohortId, subgroupId)));
  }

  /// Reloads a cohort after one of its subgroups was started from the group activation sheet.
  void subgroupActivated(int cohortId) => _reload(cohortId);

  Future<CohortStudentsAdded> addStudents(
    int cohortId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) async {
    final result = await _repository.addStudents(
      cohortId,
      studentIds,
      firstPeriod: firstPeriod,
    );
    _reloadStudents(cohortId);
    return result;
  }

  CohortDiscountsRepository get _discounts =>
      _ref.read(cohortDiscountsRepositoryProvider);

  /// The student's discount in the group, so much off each month; replaces the one they had. The
  /// list reloads: a discount can settle the month, so the payment state moves with it. The sheet
  /// reads the discount afresh each time it opens, so nothing is kept here.
  Future<void> setDiscount(int cohortId, int studentId, num amount) async {
    await _discounts.set(studentId, cohortId, amount);
    _reloadStudents(cohortId);
  }

  Future<void> removeDiscount(int cohortId, int discountId) async {
    await _discounts.remove(discountId);
    _reloadStudents(cohortId);
  }

  Future<void> leave(int cohortId, int studentId, String reason) async {
    await _repository.leave(cohortId, studentId, reason);
    _reloadStudents(cohortId);
  }

  /// Confirms the transfer [preview] showed (see [TransferRepository.confirm]).
  Future<TransferResult> transfer(
    TransferRequest request,
    TransferPreview preview, {
    required String idempotencyKey,
    String? reason,
  }) async {
    final result = await _ref
        .read(transferRepositoryProvider)
        .confirm(
          request,
          preview,
          idempotencyKey: idempotencyKey,
          reason: reason,
        );
    _reloadStudents(request.sourceId);
    _reloadStudents(request.targetId);
    // The target group charges on arrival: the students' balances and groups are new.
    _ref.invalidate(myStudentsProvider);
    for (final id in transferStudentIds(request)) {
      _ref
        ..invalidate(studentDetailProvider(id))
        ..invalidate(studentGroupsOverviewProvider(id));
    }
    return result;
  }

  void _reloadLists() => _ref
    ..invalidate(clusterGroupsListProvider)
    ..invalidate(clusterCohortsProvider)
    ..invalidate(cohortOptionsProvider);

  void _reload(int id) {
    _reloadLists();
    _ref.invalidate(clusterGroupDetailProvider(id));
  }

  void _reloadStudents(int id) {
    _reload(id);
    _ref
      ..invalidate(cohortStudentsProvider(id))
      ..invalidate(cohortLeftStudentsProvider(id));
  }
}
