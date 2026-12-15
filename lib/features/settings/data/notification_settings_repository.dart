import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/settings/domain/notification_setting.dart';

final notificationSettingsRepositoryProvider =
    Provider<NotificationSettingsRepository>(
      (ref) => NotificationSettingsRepository(ref.watch(dioProvider)),
    );

/// Which notifications the branch gets (`nizom-docs/api/notifications.md`, "Настройки филиала").
/// Manager — the own branch; SuperAdmin — [centerId] is required.
class NotificationSettingsRepository {
  NotificationSettingsRepository(this._dio);

  final Dio _dio;

  Future<List<NotificationSetting>> getAll({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/notifications/settings',
        queryParameters: {'centerId': ?centerId},
      );
      return response.dataList(NotificationSetting.fromJson);
    });
  }

  /// `PUT /settings/{type}`: on or off for the whole branch (a required one — 400).
  Future<void> setEnabled(String type, bool enabled, {int? centerId}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/notifications/settings/$type',
        data: {'enabled': enabled},
        queryParameters: {'centerId': ?centerId},
      );
    });
  }
}
