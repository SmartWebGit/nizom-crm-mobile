import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/groups/data/transfer_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/transfer_providers.dart';

/// Confirms the transfers of one dialog. It moves money, so the same body sent again (a resend
/// after a lost answer) carries the same `Idempotency-Key`, and a changed one a new key.
class TransferConfirmation {
  String? _key;
  (TransferRequest, String, String?)? _body;

  Future<TransferResult> send(
    WidgetRef ref,
    TransferRequest request,
    TransferPreview preview, {
    String? reason,
  }) async {
    final fingerprints = preview.movable.map((s) => s.fingerprint).join(',');
    final body = (request, fingerprints, reason);
    if (_body != body) {
      _body = body;
      _key = createIdempotencyKey();
    }
    final send = switch (request.kind) {
      TransferKind.group => ref.read(groupMemberActionsProvider).transfer,
      TransferKind.cohort => ref.read(cohortActionsProvider).transfer,
    };
    try {
      return await send(
        request,
        preview,
        idempotencyKey: _key!,
        reason: reason,
      );
    } on ApiException catch (error) {
      // The wallet, a charge or the day changed: show the new sums to confirm them.
      if (error.code == TransferRepository.staleCode ||
          error.code == firstPeriodRequiredCode) {
        ref.invalidate(transferPreviewProvider(request));
      }
      if (error.code == idempotencyKeyReusedCode) _body = null;
      rethrow;
    }
  }
}
