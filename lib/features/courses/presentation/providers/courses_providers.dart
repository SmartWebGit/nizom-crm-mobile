import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// What was typed in the search box above the courses.
class CoursesSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final coursesSearchProvider =
    NotifierProvider.autoDispose<CoursesSearch, String>(CoursesSearch.new);

/// The status tab above the courses; `null` is "All".
class CoursesStatusFilter extends Notifier<GroupStatus?> {
  @override
  GroupStatus? build() => null;

  void set(GroupStatus? value) => state = value;
}

final coursesStatusProvider =
    NotifierProvider.autoDispose<CoursesStatusFilter, GroupStatus?>(
      CoursesStatusFilter.new,
    );

/// The lengths the filter offers, in months (a course is a whole number of them, `CourseFormRules`
/// allows up to 60).
const coursesDurationOptions = [1, 2, 3, 4, 5, 6, 8, 9, 10, 12, 18, 24];

/// The length filter above the courses, in whole months (the server matches it exactly); `null` is
/// "All".
class CoursesDurationFilter extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? months) => state = months;
}

final coursesDurationProvider =
    NotifierProvider.autoDispose<CoursesDurationFilter, int?>(
      CoursesDurationFilter.new,
    );

/// The branch's courses page by page; reloads from page 1 when the search, the status or a
/// SuperAdmin's branch changes.
class CoursesNotifier extends PagedNotifier<Course> {
  @override
  Future<PagedState<Course>> build() {
    ref
      ..watch(coursesSearchProvider)
      ..watch(coursesStatusProvider)
      ..watch(coursesDurationProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<Course>> fetchPage(int pageNumber, int pageSize) {
    return ref
        .read(coursesRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          name: ref.read(coursesSearchProvider),
          status: ref.read(coursesStatusProvider),
          durationInMonth: ref.read(coursesDurationProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final coursesProvider =
    AsyncNotifierProvider.autoDispose<CoursesNotifier, PagedState<Course>>(
      CoursesNotifier.new,
    );

/// One course's card.
final courseDetailProvider = FutureProvider.autoDispose.family<Course, int>(
  (ref, id) => ref.watch(coursesRepositoryProvider).getById(id),
);

/// The groups of one course.
final courseGroupsProvider = FutureProvider.autoDispose
    .family<List<Group>, int>(
      (ref, id) => ref.watch(coursesRepositoryProvider).groups(id),
    );

/// This month's money of one course so far (Dushanbe's month); `null` when it had none.
final courseIncomeProvider = FutureProvider.autoDispose
    .family<CourseIncome?, int>((ref, id) {
      final now = dushanbeNow();
      return ref
          .watch(coursesRepositoryProvider)
          .income(
            id,
            year: now.year,
            month: now.month,
            centerId: ref.watch(centerIdFilterProvider),
          );
    });
