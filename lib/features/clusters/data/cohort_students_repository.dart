import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';

final cohortStudentsRepositoryProvider = Provider<CohortStudentsRepository>(
  (ref) => CohortStudentsRepository(ref.watch(dioProvider)),
);

/// Who studies in a cluster group (`nizom-docs/api/clusters.md`): the list, adding and leaving.
/// Roles Admin, Manager and SuperAdmin.
class CohortStudentsRepository {
  CohortStudentsRepository(this._dio);

  final Dio _dio;

  /// `GET /api/ClusterGroup/{id}/students` (or `/left-students` with [left]), the whole list.
  Future<List<CohortStudent>> getStudents(int cohortId, {bool left = false}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/ClusterGroup/$cohortId/${left ? 'left-students' : 'students'}',
      );
      return response.page(CohortStudent.fromJson).data;
    });
  }

  /// `POST /api/ClusterGroup/{id}/students`: into a running group each pays the current period at
  /// once, as [firstPeriod] says. A student who left comes back the same way.
  Future<CohortStudentsAdded> addStudents(
    int cohortId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/ClusterGroup/$cohortId/students',
        data: {'studentIds': studentIds},
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
      );
      return response.dataObject(
        CohortStudentsAdded.fromJson,
        orElse: () => const CohortStudentsAdded(),
      );
    });
  }

  /// `POST /api/ClusterGroup/{id}/students/{studentId}/leave` with the reason.
  Future<void> leave(int cohortId, int studentId, String reason) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/ClusterGroup/$cohortId/students/$studentId/leave',
        data: {'reason': reason.trim()},
      );
    });
  }
}
