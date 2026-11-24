import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';

final mentorsRepositoryProvider = Provider<MentorsRepository>(
  (ref) => MentorsRepository(ref.watch(dioProvider)),
);

/// `/api/Mentor/...` (`nizom-docs/api/mentors.md`).
class MentorsRepository {
  MentorsRepository(this._dio);

  final Dio _dio;

  /// `GET /Mentor/simple` -> `{ data: [{ id, fullName }] }`: every teacher, by name, without
  /// paging. Roles: SuperAdmin, Admin, Manager. `[]` when there are no teachers.
  Future<List<MentorOption>> getSimple() {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>('/Mentor/simple');
      final body = response.data;
      if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
      return ApiResponse<List<MentorOption>>.fromJson(
        body,
        (data) => [
          if (data is List)
            for (final item in data)
              if (item is Map<String, dynamic>) MentorOption.fromJson(item),
        ],
      ).data;
    });
  }
}
