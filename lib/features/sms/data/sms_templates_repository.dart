import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';

final smsTemplatesRepositoryProvider = Provider<SmsTemplatesRepository>(
  (ref) => SmsTemplatesRepository(ref.watch(dioProvider)),
);

/// The automatic SMS of a branch: text and switch per event (`/api/sms-templates`,
/// `nizom-docs/api/sms-templates.md`). Admin, Manager and SuperAdmin; [centerId] only for a
/// SuperAdmin (without it — "all branches": only the switches work).
class SmsTemplatesRepository {
  SmsTemplatesRepository(this._dio);

  final Dio _dio;

  /// `GET /events` and `GET /sms-templates`: the catalogue and the branch's texts in [language]
  /// (none — the branch's own language).
  Future<SmsTemplatesList> getAll({int? centerId, String? language}) {
    return guardApi(() async {
      final events = await _dio.get<JsonObject>('/sms-templates/events');
      final templates = await _dio.get<JsonObject>(
        '/sms-templates',
        queryParameters: {'centerId': ?centerId, 'language': ?language},
      );
      final infos = [
        for (final info in events.dataList((json) => json))
          ?SmsEventInfo.fromJson(info),
      ];
      return SmsTemplatesList(
        events: infos,
        templates: {
          for (final template in templates.dataList(_template).nonNulls)
            template.event: template,
        },
      );
    });
  }

  static SmsTemplate? _template(Map<String, dynamic> json) {
    final event = SmsEventType.parse(json['eventType']);
    return event == null ? null : SmsTemplate.fromJson(json, event);
  }

  /// `PUT /{eventType}`: the branch's own text in [language].
  Future<void> save(
    SmsEventType event,
    String body, {
    int? centerId,
    String? language,
  }) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/sms-templates/${event.key}',
        data: {'body': body},
        queryParameters: {'centerId': ?centerId, 'language': ?language},
      );
    });
  }

  /// `DELETE /{eventType}`: back to the standard text of [language].
  Future<void> reset(SmsEventType event, {int? centerId, String? language}) {
    return guardApi(() async {
      await _dio.delete<JsonObject>(
        '/sms-templates/${event.key}',
        queryParameters: {'centerId': ?centerId, 'language': ?language},
      );
    });
  }

  /// `PATCH /{eventType}/toggle`: the event on or off (for a SuperAdmin without a branch — in every
  /// branch at once). An Admin may not switch a cash-desk SMS off (403).
  Future<void> toggle(SmsEventType event, bool enabled, {int? centerId}) {
    return guardApi(() async {
      await _dio.patch<JsonObject>(
        '/sms-templates/${event.key}/toggle',
        queryParameters: {'centerId': ?centerId, 'enabled': enabled},
      );
    });
  }

  /// `POST /{eventType}/test`: a test SMS to [phoneNumber], even when the event is off.
  Future<void> test(SmsEventType event, String phoneNumber, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/sms-templates/${event.key}/test',
        queryParameters: {'centerId': ?centerId, 'phoneNumber': phoneNumber},
      );
    });
  }
}
