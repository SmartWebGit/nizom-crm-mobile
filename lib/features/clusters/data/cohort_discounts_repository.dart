import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_discount.dart';

final cohortDiscountsRepositoryProvider = Provider<CohortDiscountsRepository>(
  (ref) => CohortDiscountsRepository(ref.watch(dioProvider)),
);

/// A student's monthly discount in a cluster group (`/api/Discounts/cluster`,
/// `nizom-docs/api/discounts.md`). Roles Admin, Manager and SuperAdmin; a student of another
/// branch is 404.
class CohortDiscountsRepository {
  CohortDiscountsRepository(this._dio);

  final Dio _dio;

  /// `GET /Discounts/cluster?studentId=&clusterGroupId=`: the discount in force, or `null`.
  Future<CohortDiscount?> current(int studentId, int cohortId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Discounts/cluster',
        queryParameters: {'studentId': studentId, 'clusterGroupId': cohortId},
      );
      // `id == 0` is the server's "no discount" (the web skips it too).
      final found = response
          .dataList(CohortDiscount.fromJson)
          .where((d) => d.id != 0 && d.amount > 0);
      return found.isEmpty ? null : found.first;
    });
  }

  /// `POST /Discounts/cluster`: so much off each month, replacing the one the student had. When
  /// this month is already paid the difference goes back to (or off) the wallet at once.
  Future<void> set(int studentId, int cohortId, num amount) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Discounts/cluster',
        data: {
          'studentId': studentId,
          'clusterGroupId': cohortId,
          'discountAmount': amount,
        },
      );
    });
  }

  /// `DELETE /Discounts/cluster/{id}`: takes the discount off.
  Future<void> remove(int discountId) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Discounts/cluster/$discountId');
    });
  }
}
