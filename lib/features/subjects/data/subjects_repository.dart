import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/subjects/domain/subject.dart';

final subjectsRepositoryProvider = Provider<SubjectsRepository>(
  (ref) => SubjectsRepository(ref.watch(dioProvider)),
);

/// `/api/Subject` (`nizom-docs/api/subjects.md`). Roles: SuperAdmin, Admin, Manager. A subject is
/// added and renamed only in one's own branch (a SuperAdmin has none: 400).
class SubjectsRepository {
  SubjectsRepository(this._dio);

  final Dio _dio;

  /// `GET /api/Subject`: the branch's subjects by name (a SuperAdmin: every branch's).
  Future<List<Subject>> getAll() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Subject');
      return response.dataList(Subject.fromJson);
    });
  }

  /// `POST /api/Subject` `{ name }` (201). The same name in the branch is a 400.
  Future<void> create(String name) {
    return guardApi(() async {
      await _dio.post<JsonObject>('/Subject', data: {'name': name.trim()});
    });
  }

  /// `PUT /api/Subject/{id}` `{ name }`.
  Future<void> rename(int id, String name) {
    return guardApi(() async {
      await _dio.put<JsonObject>('/Subject/$id', data: {'name': name.trim()});
    });
  }

  /// `DELETE /api/Subject/{id}`: refused (400) while a cluster, a subgroup or a teacher uses it.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Subject/$id');
    });
  }
}
