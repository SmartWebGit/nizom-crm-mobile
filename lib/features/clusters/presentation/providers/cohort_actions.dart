import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohort_discounts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohort_students_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_result.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_plan.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/groups/data/transfer_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';

final cohortActionsProvider = Provider<CohortActions>(CohortActions.new);

/// What the staff do with a cluster group: create, change, activate and delete it, its subgroups
/// (teachers, classroom, dates) and its students. After each, what shows the group reloads here.
class CohortActions {
  CohortActions(this._ref);

  final Ref _ref;

  CohortsRepository get _repository => _ref.read(cohortsRepositoryProvider);

  CohortStudentsRepository get _students =>
      _ref.read(cohortStudentsRepositoryProvider);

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

  /// Returns the server's account of the charges, if it sent one. See
  /// [CohortsRepository.activate].
  Future<String?> activate(
    ClusterGroup cohort, {
    FirstPeriod? firstPeriod,
  }) async {
    final message = await _repository.activate(
      cohort.id,
      firstPeriod: firstPeriod,
    );
    _reloadBilling(cohort);
    return message;
  }

  /// See [CohortsRepository.setBillingStart].
  Future<void> setBillingStart(
    ClusterGroup cohort,
    DateTime date, {
    int? months,
  }) async {
    await _repository.setBillingStart(cohort.id, date, months: months);
    _reloadBilling(cohort);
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

  /// Lessons on picked dates; returns who got which of them.
  Future<LessonDatesResult> setLessonDates(
    int cohortId,
    int subgroupId,
    SubgroupDatesPlan plan, {
    bool confirmMentorConflict = false,
  }) async {
    final result = await _repository.setLessonDates(
      cohortId,
      subgroupId,
      plan,
      confirmMentorConflict: confirmMentorConflict,
    );
    _reloadSchedule(cohortId, subgroupId);
    return result;
  }

  /// Lessons on days of the week inside a term.
  Future<void> reschedule(
    int cohortId,
    int subgroupId,
    SubgroupWeekPlan plan, {
    bool confirmMentorConflict = false,
  }) async {
    await _repository.reschedule(
      cohortId,
      subgroupId,
      plan,
      confirmMentorConflict: confirmMentorConflict,
    );
    _reloadSchedule(cohortId, subgroupId);
  }

  /// Reloads a cohort after one of its subgroups was started from the group activation sheet.
  void subgroupActivated(int cohortId) => _reload(cohortId);

  Future<CohortStudentsAdded> addStudents(
    int cohortId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) async {
    final result = await _students.addStudents(
      cohortId,
      studentIds,
      firstPeriod: firstPeriod,
    );
    _reloadStudents(cohortId, studentIds: studentIds);
    return result;
  }

  CohortDiscountsRepository get _discounts =>
      _ref.read(cohortDiscountsRepositoryProvider);

  /// The student's discount in the group, so much off each month; replaces the one they had. The
  /// list reloads: a discount can settle the month, so the payment state moves with it. The sheet
  /// reads the discount afresh each time it opens, so nothing is kept here.
  Future<void> setDiscount(int cohortId, int studentId, num amount) async {
    await _discounts.set(studentId, cohortId, amount);
    _reloadStudents(cohortId, studentIds: [studentId]);
  }

  Future<void> removeDiscount(
    int cohortId,
    int discountId, {
    required int studentId,
  }) async {
    await _discounts.remove(discountId);
    _reloadStudents(cohortId, studentIds: [studentId]);
  }

  Future<void> leave(int cohortId, int studentId, String reason) async {
    await _students.leave(cohortId, studentId, reason);
    _reloadStudents(cohortId, studentIds: [studentId]);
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
    final ids = transferStudentIds(request);
    _reloadStudents(request.sourceId, studentIds: ids);
    _reloadStudents(request.targetId);
    // The target group charges on arrival: the students' balances and groups are new.
    _ref.invalidate(myStudentsProvider);
    return result;
  }

  /// The lists of cluster groups and the home's "dates run out", which new dates empty.
  void _reloadLists() => _ref
    ..invalidate(clusterGroupsListProvider)
    ..invalidate(clusterCohortsProvider)
    ..invalidate(cohortOptionsProvider)
    ..invalidate(deskExpiringSubgroupsProvider);

  void _reload(int id) {
    _reloadLists();
    _ref.invalidate(clusterGroupDetailProvider(id));
  }

  void _reloadStudents(int id, {List<int> studentIds = const []}) {
    _reload(id);
    _ref
      ..invalidate(cohortStudentsProvider(id))
      ..invalidate(cohortLeftStudentsProvider(id))
      ..invalidate(deskDebtsProvider)
      ..invalidate(deskUpcomingProvider)
      ..invalidate(debtorsProvider)
      ..invalidate(upcomingPaymentsProvider);
    for (final studentId in studentIds) {
      _ref
        ..invalidate(studentDetailProvider(studentId))
        ..invalidate(studentGroupsOverviewProvider(studentId))
        ..invalidate(studentWalletAccountProvider(studentId))
        ..invalidate(studentPaymentSummaryProvider(studentId))
        ..invalidate(walletRecentLogsProvider(studentId))
        ..invalidate(walletHistoryProvider(studentId));
    }
  }

  /// The launch and the billing start move the students' payments and every subgroup's journal.
  void _reloadBilling(ClusterGroup cohort) {
    _reloadStudents(cohort.id);
    for (final subgroup in cohort.subgroups) {
      reloadGroupData(_ref, subgroup.groupId);
    }
  }

  /// New lessons of one subgroup: its card, its own screen and its journal.
  void _reloadSchedule(int cohortId, int subgroupId) {
    _reload(cohortId);
    _ref.invalidate(subgroupScheduleProvider((cohortId, subgroupId)));
    reloadGroupData(_ref, subgroupId);
  }
}
