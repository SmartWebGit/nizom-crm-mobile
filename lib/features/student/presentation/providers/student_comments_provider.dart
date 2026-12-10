import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_journal_comment.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// Every mentor comment to the signed-in student, page by page, newest first.
class StudentCommentsNotifier extends PagedNotifier<StudentJournalComment> {
  @override
  Future<PagedState<StudentJournalComment>> build() {
    ref.watch(selfStudentIdProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<StudentJournalComment>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final id = ref.read(selfStudentIdProvider);
    if (id == null) {
      return const PaginatedResponse(
        pageNumber: 1,
        pageSize: 0,
        totalPages: 1,
        totalRecords: 0,
        data: [],
      );
    }
    return ref
        .read(userRepositoryProvider)
        .studentJournalCommentsPage(
          id,
          pageNumber: pageNumber,
          pageSize: pageSize,
        );
  }
}

final studentAllCommentsProvider =
    AsyncNotifierProvider.autoDispose<
      StudentCommentsNotifier,
      PagedState<StudentJournalComment>
    >(StudentCommentsNotifier.new);
