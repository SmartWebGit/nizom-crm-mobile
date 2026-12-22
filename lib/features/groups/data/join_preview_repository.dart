import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/groups/domain/join_preview.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';

final joinPreviewRepositoryProvider = Provider<JoinPreviewRepository>(
  (ref) => JoinPreviewRepository(ref.watch(dioProvider)),
);

/// What is joined, and by whom. [studentId] `null`: several students, the course price without
/// discounts.
typedef JoinTarget = ({TransferKind kind, int targetId, int? studentId});

/// `GET /api/StudentGroup/group/{id}/join-preview` and `GET /api/ClusterGroup/{id}/join-preview`:
/// what adding or returning a student today would charge. Saves nothing.
class JoinPreviewRepository {
  JoinPreviewRepository(this._dio);

  final Dio _dio;

  Future<JoinPreview> get(JoinTarget target) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        switch (target.kind) {
          TransferKind.group =>
            '/StudentGroup/group/${target.targetId}/join-preview',
          TransferKind.cohort =>
            '/ClusterGroup/${target.targetId}/join-preview',
        },
        queryParameters: {'studentId': ?target.studentId},
      );
      return response.dataObject(JoinPreview.fromJson);
    });
  }
}
