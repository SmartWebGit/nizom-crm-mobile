import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

/// What the search asks the server for, two letters or more. The lists below watch it instead of
/// taking it as an argument, so the rows found before stay on the screen until the new ones come.
final searchQueryProvider = NotifierProvider.autoDispose<SearchQuery, String>(
  SearchQuery.new,
);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) => state = text;
}

/// There is no search endpoint on the server: as on the web, each kind is looked for in its own
/// list, the first few rows are enough and a longer list is narrowed by typing.
const int _rows = 5;

final searchStudentsProvider =
    FutureProvider.autoDispose<PaginatedResponse<StudentListItem>>(
      (ref) => ref
          .watch(studentsRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: _rows,
            search: ref.watch(searchQueryProvider),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

final searchCandidatesProvider =
    FutureProvider.autoDispose<PaginatedResponse<Candidate>>(
      (ref) => ref
          .watch(candidatesRepositoryProvider)
          .page(
            pageNumber: 1,
            pageSize: _rows,
            search: ref.watch(searchQueryProvider),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

final searchGroupsProvider =
    FutureProvider.autoDispose<PaginatedResponse<Group>>(
      (ref) => ref
          .watch(groupsRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: _rows,
            name: ref.watch(searchQueryProvider),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

/// `Group/paginated` has course groups only, so the cluster groups are asked for separately.
final searchCohortsProvider =
    FutureProvider.autoDispose<PaginatedResponse<ClusterGroup>>(
      (ref) => ref
          .watch(clusterGroupsRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: _rows,
            name: ref.watch(searchQueryProvider),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

final searchMentorsProvider =
    FutureProvider.autoDispose<PaginatedResponse<MentorProfile>>(
      (ref) => ref
          .watch(mentorsRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: _rows,
            search: ref.watch(searchQueryProvider),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

final searchEmployeesProvider =
    FutureProvider.autoDispose<PaginatedResponse<Employee>>(
      (ref) => ref
          .watch(employeesRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: _rows,
            search: ref.watch(searchQueryProvider),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );
