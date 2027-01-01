import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';

/// Courses for filter pickers. Scoped to the signed-in account and selected center so switching
/// accounts or branches never leaks stale courses.
final courseOptionsProvider = FutureProvider<List<CourseOption>>((ref) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return ref
      .watch(coursesRepositoryProvider)
      .simple(centerId: ref.watch(centerIdFilterProvider));
});
