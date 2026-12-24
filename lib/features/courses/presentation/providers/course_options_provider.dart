import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';

/// Courses for filter pickers. Kept alive for the session: the list rarely changes; a
/// SuperAdmin's other branch has its own.
final courseOptionsProvider = FutureProvider<List<CourseOption>>(
  (ref) => ref
      .watch(coursesRepositoryProvider)
      .simple(centerId: ref.watch(centerIdFilterProvider)),
);
