import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/students_filter_provider.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// What was typed in the search box above "My students".
class MyStudentsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final myStudentsSearchProvider =
    NotifierProvider.autoDispose<MyStudentsSearch, String>(
      MyStudentsSearch.new,
    );

/// The students the role may see (a mentor's own, the staff's whole branch) page by page; reloads
/// from page 1 when the search, a filter chip or a SuperAdmin's branch changes.
class MyStudentsNotifier extends PagedNotifier<StudentListItem> {
  @override
  Future<PagedState<StudentListItem>> build() {
    ref
      ..watch(myStudentsSearchProvider)
      ..watch(studentsFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<StudentListItem>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    return ref
        .read(studentsRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          search: ref.read(myStudentsSearchProvider),
          filter: ref.read(studentsFilterProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final myStudentsProvider =
    AsyncNotifierProvider.autoDispose<
      MyStudentsNotifier,
      PagedState<StudentListItem>
    >(MyStudentsNotifier.new);

/// The Excel file of the students on screen: the same search and chips, every page.
final exportStudentsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) =>
      () => ref
          .read(studentsRepositoryProvider)
          .exportStudents(
            search: ref.read(myStudentsSearchProvider),
            filter: ref.read(studentsFilterProvider),
            centerId: ref.read(centerIdFilterProvider),
          ),
);
