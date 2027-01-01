import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/subjects/data/subjects_repository.dart';
import 'package:nizom_crm_mobile/features/subjects/domain/subject.dart';

/// The branch's subjects, all at once (a branch has a few dozen at most). Filters by the selected
/// center when a SuperAdmin picks one.
final subjectsProvider = FutureProvider.autoDispose<List<Subject>>((ref) async {
  final centerId = ref.watch(centerIdFilterProvider);
  final all = await ref.watch(subjectsRepositoryProvider).getAll();
  if (centerId == null) return all;
  return [
    for (final subject in all)
      if (subject.centerId == centerId) subject,
  ];
});

/// Whether the signed-in person may add and rename subjects. The web has one right for the whole
/// page; the server takes a new or renamed subject only into one's own branch, so a SuperAdmin
/// (no branch of their own) only deletes.
final mayEditSubjectsProvider = Provider.autoDispose<bool>((ref) {
  final role = ref.watch(currentRoleProvider);
  return can(role, AppAction.settingsSubjectsView) && role != Role.superAdmin;
});

final subjectActionsProvider = Provider<SubjectActions>(SubjectActions.new);

/// Add, rename, delete a subject; the list reloads after each.
class SubjectActions {
  SubjectActions(this._ref);

  final Ref _ref;

  SubjectsRepository get _repository => _ref.read(subjectsRepositoryProvider);

  Future<void> create(String name) async {
    await _repository.create(name);
    _ref.invalidate(subjectsProvider);
  }

  Future<void> rename(int id, String name) async {
    await _repository.rename(id, name);
    _ref.invalidate(subjectsProvider);
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _ref.invalidate(subjectsProvider);
  }
}
