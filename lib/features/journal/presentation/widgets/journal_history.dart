import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';

/// What opens the change history of a student's cell (who put the grade, what it was before);
/// `null` for a role that may not read it and for a student without a cell. [title]: the student and
/// the lesson.
VoidCallback? journalCellHistory(
  BuildContext context,
  Role? role, {
  required int? entryId,
  required String title,
}) {
  if (entryId == null || entryId == 0 || !canViewAuditHistory(role)) {
    return null;
  }
  return () => AuditHistorySheet.show(
    context,
    entityType: 'JournalEntry',
    entityId: entryId,
    title: title,
  );
}
