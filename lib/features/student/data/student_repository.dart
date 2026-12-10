import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => StudentRepository(ref.watch(dioProvider)),
);

/// What the signed-in student reads about their own study and money. `studentId` is the
/// `Student.Id`, the `userId` of `/User/me` under the student role (`api/students.md` §1).
class StudentRepository {
  StudentRepository(this._dio);

  final Dio _dio;

  /// Most lessons the server gives at once (`upcoming-lessons`, `recent-lessons`).
  static const int maxLessons = 50;

  /// `GET /api/Student/{id}/upcoming-lessons?limit=` -> the coming lessons of every current group,
  /// in date and time order (§12). No data is an empty list.
  Future<List<StudentUpcomingLesson>> upcomingLessons(
    int studentId, {
    int limit = maxLessons,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/$studentId/upcoming-lessons',
        queryParameters: {'limit': limit},
      );
      return response.dataList(StudentUpcomingLesson.fromJson);
    });
  }

  /// `GET /api/Student/{id}/recent-lessons?limit=` -> past lessons with topic, homework and the
  /// student's mark, newest first (§12.1). No data is an empty list.
  Future<List<StudentRecentLesson>> recentLessons(
    int studentId, {
    int limit = 5,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/$studentId/recent-lessons',
        queryParameters: {'limit': limit},
      );
      return response.dataList(StudentRecentLesson.fromJson);
    });
  }

  /// `GET /api/StudentAccounts/student/{id}/logs?pageNumber=&pageSize=` -> one page of the wallet
  /// history, newest first (§8). With a page number the server answers page by page.
  Future<PaginatedResponse<WalletLog>> walletLogs(
    int studentId, {
    required int pageNumber,
    required int pageSize,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/StudentAccounts/student/$studentId/logs',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return response.page(WalletLog.fromJson);
    });
  }

  /// `GET /api/OnlineReceipt/{code}/image` -> the receipt of a wallet operation as the cash desk
  /// prints it (PNG, `api/online-receipt.md`). Public, so a wrong code is a 404 like any other.
  Future<Uint8List> receiptImage(String code) {
    return guardApi(() async {
      final response = await _dio.get<List<int>>(
        '/OnlineReceipt/${Uri.encodeComponent(code)}/image',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.notFound, statusCode: 404);
      }
      return Uint8List.fromList(bytes);
    });
  }
}
