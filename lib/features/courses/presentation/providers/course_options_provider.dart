import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';

/// Courses for filter pickers. Auto-disposed and scoped to the signed-in account and selected
/// center so cold-start errors and cross-account caches never stick.
final courseOptionsProvider = FutureProvider.autoDispose<List<CourseOption>>((
  ref,
) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return ref
      .watch(coursesRepositoryProvider)
      .simple(centerId: ref.watch(centerIdFilterProvider));
});
