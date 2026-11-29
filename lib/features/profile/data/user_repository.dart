import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(dioProvider)),
);

class UserRepository {
  UserRepository(this._dio);

  final Dio _dio;

  /// `GET /api/User/me`
  Future<UserProfile> me() {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>('/User/me');
      final body = response.data;
      if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
      return ApiResponse<UserProfile>.fromJson(
        body,
        (data) => UserProfile.fromJson(data as Map<String, dynamic>),
      ).data;
    });
  }

  /// `PUT /api/Account/change-password` (the backend DTO names the new password field `password`).
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return guardApi(() async {
      await _dio.put<Object?>(
        '/Account/change-password',
        data: {
          'oldPassword': oldPassword,
          'password': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
    });
  }

  /// `PUT /api/User/change-email`
  Future<void> changeEmail({required String newEmail}) {
    return guardApi(() async {
      await _dio.put<Object?>(
        '/User/change-email',
        data: {'newEmail': newEmail.trim()},
      );
    });
  }

  /// `PUT /api/User/profile-picture` (`multipart/form-data`, field `profilePicture`).
  Future<void> updateProfilePicture({
    required Uint8List bytes,
    required String fileName,
  }) {
    return guardApi(() async {
      await _dio.put<Object?>(
        '/User/profile-picture',
        data: FormData.fromMap({
          'profilePicture': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// `GET /api/Mentor/dashboard`
  Future<MentorDashboard> mentorDashboard() {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Mentor/dashboard',
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data == null) throw const ApiException(kind: ApiErrorKind.unknown);
      return MentorDashboard.fromJson(data);
    });
  }

  /// `GET /api/MyPayroll/records`
  Future<List<MentorSalaryItem>> myPayrollRecords({int? year}) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/MyPayroll/records',
        queryParameters: year != null ? {'year': year} : null,
      );
      final items = response.data?['data'] as List<dynamic>? ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(MentorSalaryItem.fromJson)
          .toList();
    });
  }

  /// `GET /api/MyPayroll/records/{id}/payslip`: the payslip of an approved or paid month (other
  /// months answer 404).
  Future<Payslip> myPayslip(int recordId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/MyPayroll/records/$recordId/payslip',
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.notFound, statusCode: 404);
      }
      return Payslip.fromJson(data);
    });
  }

  /// `GET /api/Student/{id}`
  Future<StudentProfileDetail> studentDetail(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Student/$studentId',
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.notFound, statusCode: 404);
      }
      return StudentProfileDetail.fromJson(data);
    });
  }

  /// `GET /api/Student/{id}/summary`
  Future<StudentStudySummary> studentStudySummary(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Student/$studentId/summary',
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) return const StudentStudySummary();
      return StudentStudySummary.fromJson(data);
    });
  }

  /// `GET /api/Student/{id}/payment-summary`
  Future<StudentPaymentSummary> studentPaymentSummary(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Student/$studentId/payment-summary',
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) return const StudentPaymentSummary();
      return StudentPaymentSummary.fromJson(data);
    });
  }

  /// `GET /api/Student/{id}/groups-overview`
  Future<List<StudentGroupOverviewItem>> studentGroupsOverview(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Student/$studentId/groups-overview',
      );
      final data = response.data?['data'];
      if (data is! List) return const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(StudentGroupOverviewItem.fromJson)
          .toList();
    });
  }

  /// `GET /api/StudentAccounts/student/{id}`
  Future<StudentWalletAccount?> studentWalletAccount(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/StudentAccounts/student/$studentId',
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) return null;
      return StudentWalletAccount.fromJson(data);
    });
  }

  /// `GET /api/Journal/student/{id}/comments`
  Future<List<StudentJournalComment>> studentJournalComments(
    int studentId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Journal/student/$studentId/comments',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      final data = response.data?['data'];
      if (data is! List) return const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(StudentJournalComment.fromJson)
          .toList();
    });
  }
}
