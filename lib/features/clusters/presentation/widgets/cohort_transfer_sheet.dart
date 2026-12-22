import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_sheet.dart';

/// "Move to another group" of a cluster group: [TransferSheet] for one student or the ticked ones.
abstract final class CohortTransferSheet {
  /// Moves one student; `true` once moved.
  static Future<bool?> show(
    BuildContext context, {
    required int cohortId,
    required CohortStudent student,
  }) => TransferSheet.show(
    context,
    kind: TransferKind.cohort,
    sourceId: cohortId,
    studentIds: [student.studentId],
    subtitle: student.studentName,
  );

  /// Moves the ticked students in one go; `true` once moved.
  static Future<bool?> showMany(
    BuildContext context, {
    required int cohortId,
    required List<int> studentIds,
  }) => TransferSheet.show(
    context,
    kind: TransferKind.cohort,
    sourceId: cohortId,
    studentIds: studentIds,
    subtitle: context.l10n.studentsCount(studentIds.length),
  );
}
