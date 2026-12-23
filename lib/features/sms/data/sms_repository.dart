import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_balance_movement.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_settings.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log_filter.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final smsRepositoryProvider = Provider<SmsRepository>(
  (ref) => SmsRepository(ref.watch(dioProvider)),
);

/// A period of days by Dushanbe, both ends included; `null` — all time.
typedef SmsRange = ({DateTime from, DateTime to});

/// The SMS log, the summary and the campaigns (`/api/sms/*`, `nizom-docs/api/sms-monitoring.md`,
/// `sms-campaigns.md`). Admin, Manager and SuperAdmin; [centerId] counts only for a SuperAdmin.
class SmsRepository {
  SmsRepository(this._dio);

  final Dio _dio;

  Map<String, Object?> _range(SmsRange? range) => {
    if (range != null) 'from': formatApiDate(range.from),
    if (range != null) 'to': formatApiDate(range.to),
  };

  /// `GET /logs`, newest first.
  Future<PaginatedResponse<SmsLog>> logs({
    required int pageNumber,
    required int pageSize,
    SmsRange? range,
    SmsLogFilter filter = const SmsLogFilter(),
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/sms/logs',
        queryParameters: {
          ..._range(range),
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'centerId': ?centerId,
          'status': ?filter.status?.index,
          'deliveryStatus': ?filter.delivery?.index,
          'source': ?filter.source?.index,
          'eventType': ?filter.event?.index,
          'campaignId': ?filter.campaignId,
          'studentId': ?filter.studentId,
          if (filter.search.isNotEmpty) 'search': filter.search,
        },
      );
      return response.page(SmsLog.fromJson);
    });
  }

  /// `GET /logs/{id}`: the SMS with who sent it, what it is about, what happened to it and what the
  /// balance paid.
  Future<SmsLog> log(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/sms/logs/$id');
      return response.dataObject(SmsLog.fromJson, missing: _notFound);
    });
  }

  /// `POST /logs/{id}/resend`: the same text to the same number, paid from the balance; a second
  /// press gets 409, so a double tap never sends twice.
  Future<SmsLog> resend(int id) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>('/sms/logs/$id/resend');
      return response.dataObject(SmsLog.fromJson);
    });
  }

  /// `GET /summary` of the period (the server's default — the last 30 days — without one).
  Future<SmsSummary> summary({SmsRange? range, int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/sms/summary',
        queryParameters: {..._range(range), 'centerId': ?centerId},
      );
      return response.dataObject(SmsSummary.fromJson);
    });
  }

  /// `GET /balance/transactions`: what was added to the balance and taken from it, newest first. One
  /// branch at a time: a SuperAdmin without [centerId] gets 400.
  Future<PaginatedResponse<SmsBalanceMovement>> balanceMovements({
    required int pageNumber,
    required int pageSize,
    SmsRange? range,
    SmsLedgerType? type,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/sms/balance/transactions',
        queryParameters: {
          ..._range(range),
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'ledgerType': ?type?.index,
          'centerId': ?centerId,
        },
      );
      return response.page(SmsBalanceMovement.fromJson);
    });
  }

  /// `GET /campaigns`, newest first.
  Future<PaginatedResponse<SmsCampaign>> campaigns({
    required int pageNumber,
    required int pageSize,
    SmsRange? range,
    SmsCampaignStatus? status,
    SmsSource? source,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/sms/campaigns',
        queryParameters: {
          ..._range(range),
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          // The server's numbers are the enums' order (a campaign's `source`: 1 manual, 2 bulk).
          'status': ?status?.index,
          'source': ?source?.index,
          'centerId': ?centerId,
        },
      );
      return response.page(SmsCampaign.fromJson);
    });
  }

  /// `POST /campaigns/{id}/cancel`: stops a waiting or running campaign; what did not go returns to
  /// the balance.
  Future<SmsCampaign> cancelCampaign(int id) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>('/sms/campaigns/$id/cancel');
      return response.dataObject(SmsCampaign.fromJson);
    });
  }

  /// `POST /campaigns/preview`: sends nothing, says whom it reaches and what stops it.
  Future<SmsCampaignPreview> preview(SmsCampaignDraft draft, {int? centerId}) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/sms/campaigns/preview',
        data: draft.toJson(centerId: centerId),
      );
      return response.dataObject(SmsCampaignPreview.fromJson);
    });
  }

  /// `POST /campaigns`: reserves the balance and sends in the background. One [idempotencyKey]
  /// per opened form: a retry gets the same campaign back.
  Future<SmsCampaign> createCampaign(
    SmsCampaignDraft draft, {
    required String idempotencyKey,
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/sms/campaigns',
        data: draft.toJson(centerId: centerId, idempotencyKey: idempotencyKey),
      );
      return response.dataObject(SmsCampaign.fromJson);
    });
  }

  /// `GET /campaign-settings`: the branch's limits (a SuperAdmin names the branch).
  Future<SmsCampaignSettings> settings({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/sms/campaign-settings',
        queryParameters: {'centerId': ?centerId},
      );
      return response.dataObject(
        SmsCampaignSettings.fromJson,
        orElse: SmsCampaignSettings.new,
      );
    });
  }

  /// `PUT /campaign-settings`: replaces every limit at once.
  Future<void> saveSettings(SmsCampaignSettings settings) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/sms/campaign-settings',
        data: settings.toJson(),
      );
    });
  }

  static const _notFound = ApiException(
    kind: ApiErrorKind.notFound,
    statusCode: 404,
  );
}
