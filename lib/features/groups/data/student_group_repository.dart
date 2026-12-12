import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';

final studentGroupRepositoryProvider = Provider<StudentGroupRepository>(
  (ref) => StudentGroupRepository(ref.watch(dioProvider)),
);

/// Who is in a course group (`/api/StudentGroup`, `nizom-docs/api/student-groups.md`): the lists,
/// and for the branch's staff adding, moving, letting go, bringing back and removing students.
/// Money moves on the server: adding to a started group takes the first period from the wallet.
class StudentGroupRepository {
  StudentGroupRepository(this._dio);

  final Dio _dio;

  /// `GET /api/StudentGroup/group/{groupId}`, without paging: everyone in one page. Memberships
  /// marked as left are dropped (they have their own list).
  Future<List<GroupStudent>> getGroupStudents(int groupId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/StudentGroup/group/$groupId',
      );
      return response
          .dataList(GroupStudent.fromJson)
          .where((student) => !student.isLeft)
          .toList();
    });
  }

  /// `GET /api/StudentGroup/group/{groupId}/left-students`, everyone in one page.
  Future<List<LeftGroupStudent>> getLeftStudents(int groupId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/StudentGroup/group/$groupId/left-students',
      );
      return response.dataList(LeftGroupStudent.fromJson);
    });
  }

  /// `code` of "the group started today with an earlier payment start: say how the first period is
  /// paid" (nothing saved).
  static const firstPeriodRequiredCode = 'JOIN_FIRST_PERIOD_REQUIRED';

  /// `POST /group/{groupId}/students`: adds the students (or brings back those who were in it).
  Future<void> addStudents(
    int groupId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/StudentGroup/group/$groupId/students',
        data: studentIds,
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
      );
    });
  }

  /// `PUT /transfer-student-group/bulk/{from}/{to}`: moves the students; paid days count in the new
  /// group. Returns the server's summary (who moved, whose payment to check by hand).
  Future<String?> transfer(
    int fromGroupId,
    int toGroupId,
    List<int> studentIds, {
    FirstPeriod? firstPeriod,
  }) {
    return guardApi(() async {
      final response = await _dio.put<JsonObject>(
        '/StudentGroup/transfer-student-group/bulk/$fromGroupId/$toGroupId',
        data: studentIds,
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
      );
      return nonEmptyString(response.data?['message']);
    });
  }

  /// `PUT /left-student-from-group/{studentId}/{groupId}?leftReason=`: the student left; their
  /// future lessons go, the money stays.
  Future<void> leave(int studentId, int groupId, String reason) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/StudentGroup/left-student-from-group/$studentId/$groupId',
        queryParameters: {'leftReason': reason},
      );
    });
  }

  /// `PUT /reverse-left-student-from-group/{studentId}/{groupId}`: a student who left is back; the
  /// months away are not charged.
  Future<void> bringBack(int studentId, int groupId) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/StudentGroup/reverse-left-student-from-group/$studentId/$groupId',
      );
    });
  }

  /// `DELETE /student/{studentId}/group/{groupId}`: takes the membership off the lists; past
  /// marks stay in the journal.
  Future<void> remove(int studentId, int groupId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>(
        '/StudentGroup/student/$studentId/group/$groupId',
      );
    });
  }
}
