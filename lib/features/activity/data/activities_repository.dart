import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/activity_type.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => ActivitiesRepository(ref.watch(dioProvider)),
);

/// `GET /api/Activities/recent` (`nizom-docs/api/activities.md`): SuperAdmin, Admin, Manager.
/// Admin and Manager always get their own branch; a SuperAdmin without a branch gets all of them.
class ActivitiesRepository {
  ActivitiesRepository(this._dio);

  final Dio _dio;

  /// A page of the feed, newest first; [centerId] is read for a SuperAdmin only, [type] keeps
  /// one kind of event.
  Future<PaginatedResponse<ActivityItem>> getPage({
    required int pageNumber,
    required int pageSize,
    int? centerId,
    ActivityType? type,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Activities/recent',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'centerId': ?centerId,
          if (type != null) 'type': type.value,
        },
      );
      return response.page(ActivityItem.fromJson);
    });
  }
}
