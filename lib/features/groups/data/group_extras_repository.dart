import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/groups/domain/mentor_assignment.dart';

final groupExtrasRepositoryProvider = Provider<GroupExtrasRepository>(
  (ref) => GroupExtrasRepository(ref.watch(dioProvider)),
);

/// What the staff add to a course group besides its form: extra teachers (`/api/MentorGroup`,
/// `mentor-groups.md`) and a student's monthly discount in it (`/api/Discounts`, `discounts.md`).
class GroupExtrasRepository {
  GroupExtrasRepository(this._dio);

  final Dio _dio;

  /// `code` of "the teacher has no salary contract for today".
  static const mentorNoContractCode = 'MENTOR_NO_CONTRACT';

  /// `GET /MentorGroup/group/{groupId}`: the group's extra teachers.
  Future<List<MentorAssignment>> mentors(int groupId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/MentorGroup/group/$groupId',
      );
      return response.dataList(MentorAssignment.fromJson);
    });
  }

  /// `POST /MentorGroup/group/{groupId}/mentors`: those already in the group are skipped.
  Future<void> addMentors(int groupId, List<int> mentorIds) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/MentorGroup/group/$groupId/mentors',
        data: mentorIds,
      );
    });
  }

  /// `DELETE /MentorGroup?id=`: the teacher leaves the group; their future lessons go to the rest.
  Future<void> removeMentor(int assignmentId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>(
        '/MentorGroup',
        queryParameters: {'id': assignmentId},
      );
    });
  }

  /// `POST /Discounts`: so much off each month for the student in the group, replacing the one
  /// they had. When this month is already paid the difference goes back to (or off) the wallet.
  Future<void> setDiscount(int studentId, int groupId, num amount) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Discounts',
        data: {
          'studentId': studentId,
          'groupId': groupId,
          'discountAmount': amount,
        },
      );
    });
  }

  /// `DELETE /Discounts/{id}`: takes the discount off.
  Future<void> removeDiscount(int discountId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Discounts/$discountId');
    });
  }
}
