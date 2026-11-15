import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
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
}
