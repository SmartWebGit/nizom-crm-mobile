import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The groups list: reloads from page 1 whenever the filter or the selected center changes.
class GroupsListNotifier extends PagedNotifier<Group> {
  @override
  Future<PagedState<Group>> build() {
    ref.watch(groupsFilterProvider);
    ref.watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<Group>> fetchPage(int pageNumber, int pageSize) {
    final filter = ref.read(groupsFilterProvider);
    return ref
        .read(groupsRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          name: filter.search,
          status: filter.status,
          courseId: filter.courseId,
          mentorId: filter.mentorId,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final groupsListProvider =
    AsyncNotifierProvider.autoDispose<GroupsListNotifier, PagedState<Group>>(
      GroupsListNotifier.new,
    );
