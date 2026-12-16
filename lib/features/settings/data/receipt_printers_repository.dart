import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_settings.dart';

final receiptPrintersRepositoryProvider = Provider<ReceiptPrintersRepository>(
  (ref) => ReceiptPrintersRepository(ref.watch(dioProvider)),
);

/// The branch's receipt printers and the look of its receipt (`nizom-docs/api/receipt-printing.md`).
/// [centerId] only for a SuperAdmin.
class ReceiptPrintersRepository {
  ReceiptPrintersRepository(this._dio);

  final Dio _dio;

  static const _agents = '/Center/receipt-agents';
  static const _settings = '/Center/receipt-settings';

  Future<List<ReceiptAgent>> agents({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        _agents,
        queryParameters: {'centerId': ?centerId},
      );
      return response.dataList(ReceiptAgent.fromJson);
    });
  }

  Future<ReceiptPairingCode> pairingCode({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '$_agents/pairing-code',
        queryParameters: {'centerId': ?centerId},
      );
      return response.dataObject(ReceiptPairingCode.fromJson);
    });
  }

  Future<void> rename(int id, String name, {int? centerId}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '$_agents/$id',
        data: {'name': name},
        queryParameters: {'centerId': ?centerId},
      );
    });
  }

  Future<void> disconnect(int id, {int? centerId}) {
    return guardApi(() async {
      await _dio.delete<JsonObject>(
        '$_agents/$id',
        queryParameters: {'centerId': ?centerId},
      );
    });
  }

  /// A test receipt on this very printer; 400 when printing is off.
  Future<void> testPrint(int id, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '$_agents/$id/test-print',
        queryParameters: {'centerId': ?centerId},
      );
    });
  }

  Future<ReceiptSettings> settings({int? centerId}) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        _settings,
        queryParameters: {'centerId': ?centerId},
      );
      return response.dataObject(
        ReceiptSettings.fromJson,
        orElse: ReceiptSettings.new,
      );
    });
  }

  Future<void> saveSettings(ReceiptSettings settings, {int? centerId}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        _settings,
        data: settings.toJson(),
        queryParameters: {'centerId': ?centerId},
      );
    });
  }

  /// The receipt as the printer will print it (PNG), with the form's unsaved values.
  Future<Uint8List> preview(ReceiptSettings settings, {int? centerId}) {
    return guardApi(() async {
      final response = await _dio.post<List<int>>(
        '$_settings/preview',
        data: settings.toJson(),
        queryParameters: {'centerId': ?centerId},
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return Uint8List.fromList(bytes);
    });
  }
}
