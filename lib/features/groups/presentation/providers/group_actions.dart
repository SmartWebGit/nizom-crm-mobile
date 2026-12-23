import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/group_activation_repository.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';

final groupActionsProvider = Provider<GroupActions>(GroupActions.new);

/// What the branch's staff change on course groups: the details, the start, the term, the end and
/// the group itself. The form and the group's menu call this; the list, the group and
/// its journal reload here, in one place.
class GroupActions {
  GroupActions(this._ref);

  final Ref _ref;

  Future<void> create(GroupForm form, {required bool confirmConflicts}) async {
    await _ref
        .read(groupsRepositoryProvider)
        .create(form, confirmConflicts: confirmConflicts);
    _ref.invalidate(groupsListProvider);
  }

  /// A new teacher, days or time move the future lessons too, so the journal reloads.
  Future<void> update(
    int id,
    GroupForm form, {
    required bool confirmConflicts,
  }) async {
    await _ref
        .read(groupsRepositoryProvider)
        .update(id, form, confirmConflicts: confirmConflicts);
    _reloadGroup(id);
  }

  Future<void> updateImage(
    int id,
    GroupForm form,
    List<int> bytes,
    String fileName,
  ) async {
    await _ref
        .read(groupsRepositoryProvider)
        .updateImage(id, form, bytes, fileName);
    _reloadGroup(id);
  }

  /// See [GroupActivationRepository.activate]: `false` when the month's payment waits for the
  /// night job.
  Future<bool> activate(int id, {FirstPeriod? firstPeriod}) async {
    final charged = await _activation.activate(id, firstPeriod: firstPeriod);
    _reloadGroup(id);
    return charged;
  }

  Future<void> extend(int id, int months) async {
    await _activation.extend(id, months);
    _reloadGroup(id);
  }

  Future<void> complete(int id) async {
    await _activation.complete(id);
    _reloadGroup(id);
  }

  Future<void> reactivate(int id, {int? months}) async {
    await _activation.reactivate(id, months: months);
    _reloadGroup(id);
  }

  Future<void> setBillingStart(int id, DateTime date, {int? months}) async {
    await _activation.setBillingStart(id, date, months: months);
    _reloadGroup(id);
  }

  Future<void> delete(int id) async {
    await _ref.read(groupsRepositoryProvider).delete(id);
    _ref.invalidate(groupsListProvider);
  }

  GroupActivationRepository get _activation =>
      _ref.read(groupActivationRepositoryProvider);

  void _reloadGroup(int id) => reloadGroupData(_ref, id);
}

/// The list, the group, its students and its journal: dates, status, members, lessons and payments
/// may all have moved after a change to group [id].
void reloadGroupData(Ref ref, int id) {
  ref
    ..invalidate(groupsListProvider)
    ..invalidate(groupDetailProvider(id))
    ..invalidate(groupStudentsProvider(id))
    ..invalidate(groupLeftStudentsProvider(id))
    ..invalidate(journalLessonsProvider)
    ..invalidate(journalGridProvider)
    ..invalidate(journalMonthsProvider(id))
    ..invalidate(journalBlocksProvider(id));
}
