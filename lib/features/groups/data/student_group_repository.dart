import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';

final studentGroupRepositoryProvider = Provider<StudentGroupRepository>(
  (ref) => StudentGroupRepository(ref.watch(dioProvider)),
);

/// Who is in a group (`studentGroupApi` on the web). Only reading for now: adding, removing and
/// moving students are separate screens (`TASK-11`).
class StudentGroupRepository {
  StudentGroupRepository(this._dio);

  final Dio _dio;

  /// `GET /api/StudentGroup/group/{groupId}`, without paging: everyone in one page. Memberships
  /// marked as left are dropped (they have their own list).
  Future<List<GroupStudent>> getGroupStudents(int groupId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/StudentGroup/group/$groupId',
      );
      return [
        for (final item in _items(response.data)) GroupStudent.fromJson(item),
      ].where((student) => !student.isLeft).toList();
    });
  }

  /// `GET /api/StudentGroup/group/{groupId}/left-students`, everyone in one page.
  Future<List<LeftGroupStudent>> getLeftStudents(int groupId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/StudentGroup/group/$groupId/left-students',
      );
      return [
        for (final item in _items(response.data))
          LeftGroupStudent.fromJson(item),
      ];
    });
  }

  /// `data[]` of the envelope `{ statusCode, data: [...], pageNumber, ... }`.
  static Iterable<Map<String, dynamic>> _items(Map<String, dynamic>? body) {
    if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
    final data = body['data'];
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>();
  }
}
