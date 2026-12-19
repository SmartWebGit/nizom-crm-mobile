import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/activity/data/activities_repository.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The branch's feed page by page; reloads from page 1 when a SuperAdmin picks another branch.
class ActivityNotifier extends PagedNotifier<ActivityItem> {
  @override
  Future<PagedState<ActivityItem>> build() {
    ref.watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<ActivityItem>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    return ref
        .read(activitiesRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final activityProvider =
    AsyncNotifierProvider.autoDispose<
      ActivityNotifier,
      PagedState<ActivityItem>
    >(ActivityNotifier.new);
