import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(publicDioProvider)),
);

/// The anonymous `api/Account` endpoints that hand out and take back tokens
/// (`nizom-docs/api/auth.md`). They go through the public client: a 401 here is an answer about
/// the credentials or the refresh token, not "the session ran out, refresh it".
class AuthRepository {
  AuthRepository(this._publicDio);

  final Dio _publicDio;

  /// `POST /api/Account/login`. A wrong password or a locked account (`429`, code
  /// `ACCOUNT_LOCKED_OUT`) comes back as an [ApiException] carrying the backend's message.
  Future<AuthTokens> login({
    required String username,
    required String password,
  }) {
    return guardApi(() async {
      final response = await _publicDio.post<JsonObject>(
        '/Account/login',
        data: {'username': username, 'password': password},
      );
      return response.dataObject(AuthTokens.fromJson);
    });
  }

  /// `POST /api/Account/refresh`: a new pair; [refreshToken] stops working. Errors are told
  /// apart in `AuthTokenManager`.
  Future<AuthTokens> refresh(String refreshToken) {
    return guardApi(() async {
      final response = await _publicDio.post<JsonObject>(
        '/Account/refresh',
        data: {'refreshToken': refreshToken},
      );
      return response.dataObject(AuthTokens.fromJson);
    });
  }

  /// `POST /api/Account/logout`: this phone's sign-in ends on the server too. An unknown token
  /// is also a 200.
  Future<void> logout(String refreshToken) {
    return guardApi(() async {
      await _publicDio.post<Object?>(
        '/Account/logout',
        data: {'refreshToken': refreshToken},
      );
    });
  }

  /// `POST /api/parent/auth/send-code`: sends a 6-digit SMS code to a parent's phone if it is
  /// linked to at least one student (`nizom-docs/api/parent-auth.md`). Always returns 200 for any
  /// valid Tajik number so phone numbers cannot be probed.
  Future<void> sendParentCode(String phone) {
    return guardApi(() async {
      await _publicDio.post<Object?>(
        '/parent/auth/send-code',
        data: {'phone': phone},
      );
    });
  }

  /// `POST /api/parent/auth/verify`: checks the SMS code and returns a token pair for `Role.parent`.
  Future<AuthTokens> verifyParentCode({
    required String phone,
    required String code,
  }) {
    return guardApi(() async {
      final response = await _publicDio.post<JsonObject>(
        '/parent/auth/verify',
        data: {'phone': phone, 'code': code},
      );
      return response.dataObject(AuthTokens.fromJson);
    });
  }
}
