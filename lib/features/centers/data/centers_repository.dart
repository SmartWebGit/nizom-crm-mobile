import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_option.dart';

final centersRepositoryProvider = Provider<CentersRepository>(
  (ref) => CentersRepository(ref.watch(dioProvider)),
);

class CentersRepository {
  CentersRepository(this._dio);

  final Dio _dio;

  /// `GET /api/Center/simple-paginated` -> `{ data: [{ id, name }] }`
  Future<List<CenterOption>> simple() {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/Center/simple-paginated',
      );
      final items = response.data?['data'] as List<dynamic>? ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(CenterOption.fromJson)
          .toList();
    });
  }
}
