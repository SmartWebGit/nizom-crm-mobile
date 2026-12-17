import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

/// The branch's running course groups, to move or add a student to.
final groupOptionsProvider = FutureProvider.autoDispose<List<GroupOption>>(
  (ref) => ref
      .watch(groupsRepositoryProvider)
      .getOptions(centerId: ref.watch(centerIdFilterProvider)),
);

/// The branch's course groups of every status, to filter a journal by (finished ones included).
final anyStatusGroupOptionsProvider =
    FutureProvider.autoDispose<List<GroupOption>>(
      (ref) => ref
          .watch(groupsRepositoryProvider)
          .getOptions(
            centerId: ref.watch(centerIdFilterProvider),
            anyStatus: true,
          ),
    );

/// The branch's students matching a search, for adding to a group: the first page is enough, a
/// longer list is narrowed by typing.
final studentPickProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<StudentListItem>, String>(
      (ref, search) => ref
          .watch(studentsRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: studentPickPageSize,
            search: search,
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

const studentPickPageSize = 20;
