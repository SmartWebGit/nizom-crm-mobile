import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/mentor_conflict_dialog.dart';

/// Sends a request that may clash with another group's lesson of the same teacher.
///
/// It is sent first without the confirmation. If the answer is `409 MENTOR_TIME_CONFLICT`, the
/// dialog asks the user; on "Save anyway" the same request goes again with `confirmMentorConflict:
/// true`. Returns the answer, or `null` when the user does not confirm. Any other error is thrown
/// on as it is.
Future<T?> sendWithMentorConflictCheck<T>(
  BuildContext context,
  Future<T> Function({required bool confirmMentorConflict}) send,
) async {
  try {
    return await send(confirmMentorConflict: false);
  } on ApiException catch (error) {
    if (!error.isMentorTimeConflict) rethrow;
    if (!context.mounted) return null;
    final confirmed = await showMentorConflictDialog(
      context,
      conflicts: error.mentorConflicts,
    );
    if (!confirmed) return null;
    return send(confirmMentorConflict: true);
  }
}
