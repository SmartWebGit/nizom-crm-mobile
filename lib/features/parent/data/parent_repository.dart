import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/parent/domain/parent_child.dart';

final parentRepositoryProvider = Provider<ParentRepository>(
  (ref) => ParentRepository(ref.watch(dioProvider)),
);

/// API client for the parent cabinet (`nizom-docs/api/parent-auth.md`).
class ParentRepository {
  ParentRepository(this._dio);

  final Dio _dio;

  /// `GET /api/parent/children`: all children across all branches where this parent's phone is saved.
  Future<List<ParentChild>> children() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/parent/children');
      return response.dataList(ParentChild.fromJson);
    });
  }
}
