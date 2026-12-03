import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp_label.dart';

/// "Changed: Ali Karimov, 27.10.2026 15:25" under the title of a cell sheet: who touched the cell
/// last. Draws nothing when the API gave no stamp or the stamp says nothing.
class JournalAuditLine extends StatelessWidget {
  const JournalAuditLine({super.key, required this.audit});

  final AuditStamp? audit;

  @override
  Widget build(BuildContext context) {
    final text = audit?.updatedLabel(context.l10n);
    if (text == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
