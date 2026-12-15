import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/classrooms/data/classrooms_repository.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_form.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classroom_options_provider.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classrooms_providers.dart';

final classroomActionsProvider = Provider<ClassroomActions>(
  ClassroomActions.new,
);

/// What the staff do with a classroom: add, change, delete. After each, what shows classrooms
/// reloads here, in one place (the group form's picker too).
class ClassroomActions {
  ClassroomActions(this._ref);

  final Ref _ref;

  ClassroomsRepository get _repository =>
      _ref.read(classroomsRepositoryProvider);

  Future<void> create(ClassroomForm form, {int? centerId}) async {
    await _repository.create(form, centerId: centerId);
    _reloadLists();
  }

  Future<void> update(int id, ClassroomForm form) async {
    await _repository.update(id, form);
    _ref.invalidate(classroomDetailProvider(id));
    _reloadLists();
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _reloadLists();
  }

  void _reloadLists() => _ref
    ..invalidate(classroomsProvider)
    ..invalidate(classroomOptionsProvider);
}
