import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp_label.dart';

/// "Changed: Ali Karimov, 27.10.2026 15:25" under the title of a cell sheet: who touched the cell
/// last. Draws nothing when the API gave no stamp or the stamp says nothing.
///
/// With [onHistory] the line is a link to every change of the cell. A sheet does not open over a
/// sheet, so the tap closes this one first.
class JournalAuditLine extends StatelessWidget {
  const JournalAuditLine({super.key, required this.audit, this.onHistory});

  final AuditStamp? audit;
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = audit?.updatedLabel(l10n);
    if (text == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final line = Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(color: color),
    );
    final onHistory = this.onHistory;
    if (onHistory == null) return line;

    return Semantics(
      button: true,
      hint: l10n.auditHistoryAction,
      child: InkWell(
        enableFeedback: false,
        borderRadius: AppRadius.smBorder,
        onTap: () {
          Navigator.of(context).pop();
          onHistory();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.history, size: 14, color: color),
              const SizedBox(width: AppSpacing.s1h),
              Flexible(child: line),
              Icon(LucideIcons.chevronRight, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
