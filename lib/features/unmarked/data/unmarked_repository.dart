import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/unmarked/domain/unmarked_filter.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final unmarkedRepositoryProvider = Provider<UnmarkedRepository>(
  (ref) => UnmarkedRepository(ref.watch(dioProvider)),
);

/// The branch's past lessons nobody marked held, for the staff (`GET /api/Journal/unmarked-lessons`,
/// `nizom-docs/api/journal.md` §13.1). Admin and Manager get their branch; a SuperAdmin must name
/// one ([centerId]). Today's and later lessons are never in it.
class UnmarkedRepository {
  UnmarkedRepository(this._dio);

  final Dio _dio;

  /// One page, newest lesson first, narrowed by [filter].
  Future<PaginatedResponse<UnmarkedLesson>> getPage({
    required int pageNumber,
    required int pageSize,
    UnmarkedFilter filter = const UnmarkedFilter(),
    int? centerId,
  }) {
    final from = filter.from;
    final to = filter.to;
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Journal/unmarked-lessons',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (from != null) 'from': formatApiDate(from),
          if (to != null) 'to': formatApiDate(to),
          'groupId': ?filter.groupId,
          'mentorId': ?filter.mentorId,
          'centerId': ?centerId,
        },
      );
      return response.page(UnmarkedLesson.fromJson);
    });
  }
}
