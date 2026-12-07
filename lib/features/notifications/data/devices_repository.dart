import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';

final devicesRepositoryProvider = Provider<DevicesRepository>(
  (ref) => DevicesRepository(ref.watch(dioProvider)),
);

/// This phone on the backend, so push reaches it (`nizom-docs/api/push.md`, `/api/devices`).
class DevicesRepository {
  DevicesRepository(this._dio);

  final Dio _dio;

  /// FCM address kind "token" and platform "Android" (iOS comes later, with its APNs key).
  static const _registrationKindToken = 1;
  static const _platformAndroid = 1;

  /// `POST /api/devices`: registers or refreshes this phone, tied to the sign-in of
  /// [refreshToken]; returns the device id. A dead sign-in is a `401` with
  /// `REFRESH_TOKEN_INVALID`.
  Future<int> register({
    required String fcmToken,
    required String refreshToken,
    required String language,
    required String appVersion,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/devices',
        data: {
          'registrationId': fcmToken,
          'registrationKind': _registrationKindToken,
          'platform': _platformAndroid,
          'appVersion': appVersion,
          'language': language,
          'refreshToken': refreshToken,
        },
      );
      return response.dataObject((json) => (json['id'] as num?)?.toInt() ?? 0);
    });
  }
}
