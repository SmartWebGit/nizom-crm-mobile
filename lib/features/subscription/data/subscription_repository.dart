import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/subscription/domain/subscription_status.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => SubscriptionRepository(ref.watch(dioProvider)),
);

class SubscriptionRepository {
  SubscriptionRepository(this._dio);

  final Dio _dio;

  /// The branch of the token; a SuperAdmin has none and gets 400, so they never ask.
  Future<SubscriptionStatus> status() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Subscription/status');
      return response.dataObject(SubscriptionStatus.fromJson);
    });
  }
}
