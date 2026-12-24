import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// What a sheet closes with when "History" was pressed in it (`SheetHistoryButton`).
enum SheetStep { history }

/// Opens the sheet of [builder] about [record]. "History" in it (`SheetHistoryButton`) closes the
/// sheet and opens the record's history in its place: a sheet does not open over a sheet. [title]
/// names the record in the history. No [record] (`null`): the line has no history of its own.
Future<void> showSheetWithHistory(
  BuildContext context, {
  required WidgetBuilder builder,
  required AuditTarget? record,
  required String title,
}) async {
  final step = await showAppSheet<Object>(context, builder: builder);
  if (step != SheetStep.history || record == null || !context.mounted) return;
  await AuditHistorySheet.show(
    context,
    entityType: record.entityType,
    entityId: record.entityId,
    title: title,
  );
}
