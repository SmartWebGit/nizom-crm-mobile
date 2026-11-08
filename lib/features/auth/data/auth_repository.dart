import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(publicDioProvider)),
);

/// `POST /api/Account/login` (see the web's `app/api/auth.ts`).
class AuthRepository {
  AuthRepository(this._publicDio);

  final Dio _publicDio;

  /// Returns the JWT. A wrong password or a locked account (`429`, code `ACCOUNT_LOCKED_OUT`) comes
  /// back as an [ApiException] carrying the backend's message.
  Future<String> login({required String username, required String password}) {
    return guardApi(() async {
      final response = await _publicDio.post<Map<String, dynamic>>(
        '/Account/login',
        data: {'username': username, 'password': password},
      );
      final body = response.data;
      if (body == null) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }

      final token = ApiResponse<String?>.fromJson(
        body,
        (data) => data as String?,
      ).data;
      if (token == null || token.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return token;
    });
  }
}
