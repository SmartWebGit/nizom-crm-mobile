import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';

final transferRepositoryProvider = Provider<TransferRepository>(
  (ref) => TransferRepository(ref.watch(dioProvider)),
);

/// What a transfer is asked about. A record, so two equal questions are the same preview.
typedef TransferRequest = ({
  TransferKind kind,
  int sourceId,
  int targetId,

  /// Student ids joined by commas (a list would not compare by value).
  String studentIds,
  FirstPeriod? firstPeriod,

  /// The manager's decision, one student only.
  bool waive,
  num? amount,
});

/// The ids of [request].
List<int> transferStudentIds(TransferRequest request) => [
  for (final id in request.studentIds.split(',')) int.parse(id),
];

/// The same question with a typed sum for the new group.
TransferRequest withOwnSum(TransferRequest request, num amount) => (
  kind: request.kind,
  sourceId: request.sourceId,
  targetId: request.targetId,
  studentIds: request.studentIds,
  firstPeriod: request.firstPeriod,
  waive: request.waive,
  amount: amount,
);

/// Moving students in two steps (`student-group-transfer.md`, cluster groups: `clusters.md`
/// §14.4): the preview shows the money and saves nothing, the confirmation does exactly that.
class TransferRepository {
  TransferRepository(this._dio);

  final Dio _dio;

  static const staleCode = 'TRANSFER_PREVIEW_STALE';

  Map<String, Object?> _body(TransferRequest request) => {
    request.kind.sourceKey: request.sourceId,
    request.kind.targetKey: request.targetId,
    'firstPeriod': ?request.firstPeriod?.apiValue,
  };

  /// `POST .../transfer/preview`.
  Future<TransferPreview> preview(TransferRequest request) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '${request.kind.path}/preview',
        data: {
          ..._body(request),
          'studentIds': transferStudentIds(request),
          if (request.waive) 'waiveAttendedLessons': true,
          'targetAmountOverride': ?request.amount,
        },
      );
      return response.dataObject(TransferPreview.fromJson);
    });
  }

  /// `POST .../transfer/confirm` for the students of [preview] that can move, with their
  /// fingerprints. [idempotencyKey]: one per confirmation, the same on a resend.
  Future<TransferResult> confirm(
    TransferRequest request,
    TransferPreview preview, {
    required String idempotencyKey,
    String? reason,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '${request.kind.path}/confirm',
        data: {
          ..._body(request),
          'items': [
            for (final student in preview.movable)
              {
                'studentId': student.studentId,
                'fingerprint': student.fingerprint,
                'waiveAttendedLessons': request.waive,
                'targetAmountOverride': ?request.amount,
                'reason': ?reason,
              },
          ],
        },
        options: withIdempotencyKey(idempotencyKey),
      );
      return response.dataObject(TransferResult.fromJson);
    });
  }
}
