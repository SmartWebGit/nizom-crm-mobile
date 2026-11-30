import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';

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
      final response = await _dio.get<JsonObject>('/Mentor/simple');
      return response.dataList(MentorOption.fromJson);
    });
  }
}
