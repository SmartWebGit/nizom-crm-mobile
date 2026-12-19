import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/activity_type.dart';
import 'package:nizom_crm_mobile/features/activity/data/activities_repository.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The kind of event the feed is narrowed to; `null` is all.
final activityTypeProvider =
    NotifierProvider.autoDispose<FilterValue<ActivityType>, ActivityType?>(
      FilterValue.new,
    );

/// The branch's feed page by page; reloads from page 1 when a SuperAdmin picks another branch or
/// the kind changes.
class ActivityNotifier extends PagedNotifier<ActivityItem> {
  @override
  Future<PagedState<ActivityItem>> build() {
    ref
      ..watch(centerIdFilterProvider)
      ..watch(activityTypeProvider);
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
          type: ref.read(activityTypeProvider),
        );
  }
}

final activityProvider =
    AsyncNotifierProvider.autoDispose<
      ActivityNotifier,
      PagedState<ActivityItem>
    >(ActivityNotifier.new);
