import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';

final groupActionsProvider = Provider<GroupActions>(GroupActions.new);

/// What the branch's staff change on course groups. The form calls this; the list, the group and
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
    _ref
      ..invalidate(groupsListProvider)
      ..invalidate(groupDetailProvider(id))
      ..invalidate(journalLessonsProvider)
      ..invalidate(journalGridProvider)
      ..invalidate(journalMonthsProvider(id));
  }
}
