import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_form.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/courses_providers.dart';

final courseActionsProvider = Provider<CourseActions>(CourseActions.new);

/// What the staff do with a course: add, change, delete. After each, what shows courses reloads
/// here, in one place (the pickers of the group and application forms too).
class CourseActions {
  CourseActions(this._ref);

  final Ref _ref;

  CoursesRepository get _repository => _ref.read(coursesRepositoryProvider);

  Future<void> create(CourseForm form, {int? centerId}) async {
    await _repository.create(form, centerId: centerId);
    _reloadLists();
  }

  Future<void> update(int id, CourseForm form, {required int? centerId}) async {
    await _repository.update(id, form, centerId: centerId);
    _ref.invalidate(courseDetailProvider(id));
    _reloadLists();
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _reloadLists();
  }

  void _reloadLists() => _ref
    ..invalidate(coursesProvider)
    ..invalidate(courseOptionsProvider);
}
