import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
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

/// The mentor's students page by page; reloads from page 1 when the search changes.
class MyStudentsNotifier extends PagedNotifier<StudentListItem> {
  @override
  Future<PagedState<StudentListItem>> build() {
    ref.watch(myStudentsSearchProvider);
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
        );
  }
}

final myStudentsProvider =
    AsyncNotifierProvider.autoDispose<
      MyStudentsNotifier,
      PagedState<StudentListItem>
    >(MyStudentsNotifier.new);
