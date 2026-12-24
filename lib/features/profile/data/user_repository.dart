import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(dioProvider)),
);

class UserRepository {
  UserRepository(this._dio);

  final Dio _dio;

  /// `GET /api/User/me`
  Future<UserProfile> me() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/User/me');
      return response.dataObject(UserProfile.fromJson);
    });
  }

  /// `PUT /api/Account/change-password` (form-data, not JSON; the backend names the new password
  /// field `password`). Answers with a new token pair for this phone: every other device is
  /// signed out, this one too unless the pair is saved.
  Future<AuthTokens> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return guardApi(() async {
      final response = await _dio.put<JsonObject>(
        '/Account/change-password',
        data: FormData.fromMap({
          'oldPassword': oldPassword,
          'password': newPassword,
          'confirmPassword': confirmPassword,
        }),
      );
      return response.dataObject(AuthTokens.fromJson);
    });
  }

  /// `POST /api/Account/logout-all`: every device of this person is signed out, this one too.
  Future<void> logoutAll() {
    return guardApi(() async {
      await _dio.post<Object?>('/Account/logout-all');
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

  /// `GET /api/Mentor/dashboard`: the signed-in mentor's own, or, for the branch's staff, the one
  /// of [mentorId] (they have to name it).
  Future<MentorDashboard> mentorDashboard({int? mentorId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Mentor/dashboard',
        queryParameters: {'mentorId': ?mentorId},
      );
      return response.dataObject(MentorDashboard.fromJson);
    });
  }

  /// `GET /api/MyPayroll/records`
  Future<List<MentorSalaryItem>> myPayrollRecords({int? year}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/MyPayroll/records',
        queryParameters: year != null ? {'year': year} : null,
      );
      return response.dataList(MentorSalaryItem.fromJson);
    });
  }

  /// `GET /api/MyPayroll/records/{id}/payslip`: the payslip of an approved or paid month (other
  /// months answer 404).
  Future<Payslip> myPayslip(int recordId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/MyPayroll/records/$recordId/payslip',
      );
      return response.dataObject(Payslip.fromJson, missing: _notFound);
    });
  }

  /// `GET /api/MyPayroll/records/{id}/payslip/pdf`: the same payslip as a PDF file built by the
  /// server (with the QR code of the online receipt once paid). An empty answer is an error.
  Future<Uint8List> myPayslipPdf(int recordId) {
    return guardApi(() async {
      final response = await _dio.get<List<int>>(
        '/MyPayroll/records/$recordId/payslip/pdf',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return Uint8List.fromList(bytes);
    });
  }

  /// `GET /api/Student/{id}`
  Future<StudentProfileDetail> studentDetail(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Student/$studentId');
      return response.dataObject(
        StudentProfileDetail.fromJson,
        missing: _notFound,
      );
    });
  }

  /// `GET /api/Student/{id}/summary`
  Future<StudentStudySummary> studentStudySummary(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/$studentId/summary',
      );
      return response.dataObject(
        StudentStudySummary.fromJson,
        orElse: StudentStudySummary.new,
      );
    });
  }

  /// `GET /api/Student/{id}/payment-summary`
  Future<StudentPaymentSummary> studentPaymentSummary(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/$studentId/payment-summary',
      );
      return response.dataObject(
        StudentPaymentSummary.fromJson,
        orElse: StudentPaymentSummary.new,
      );
    });
  }

  /// `GET /api/Student/{id}/groups-overview`
  Future<List<StudentGroupOverviewItem>> studentGroupsOverview(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/$studentId/groups-overview',
      );
      return response.dataList(StudentGroupOverviewItem.fromJson);
    });
  }

  /// `GET /api/StudentAccounts/student/{id}`
  Future<StudentWalletAccount?> studentWalletAccount(int studentId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/StudentAccounts/student/$studentId',
      );
      return response.dataObject<StudentWalletAccount?>(
        StudentWalletAccount.fromJson,
        orElse: () => null,
      );
    });
  }

  /// `GET /api/Journal/student/{id}/comments`
  Future<List<StudentJournalComment>> studentJournalComments(
    int studentId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Journal/student/$studentId/comments',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return response.dataList(StudentJournalComment.fromJson);
    });
  }

  /// `GET /api/Journal/student/{id}/comments`, one page of them, newest first (students.md §9).
  Future<PaginatedResponse<StudentJournalComment>> studentJournalCommentsPage(
    int studentId, {
    required int pageNumber,
    required int pageSize,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Journal/student/$studentId/comments',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return response.page(StudentJournalComment.fromJson);
    });
  }

  /// A payslip or a student the API did not send: as the 404 it answers for other months.
  static const _notFound = ApiException(
    kind: ApiErrorKind.notFound,
    statusCode: 404,
  );
}
