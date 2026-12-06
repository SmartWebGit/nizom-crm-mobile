import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Cancel" and the main button of the cell sheet, with the refusal of the last save above them.
/// When the sheet saves on its own ([saves]) the main button says whether there is anything to
/// save, and a note under it says that only this cell is saved, at once.
class JournalEntryActions extends StatelessWidget {
  const JournalEntryActions({
    super.key,
    required this.saves,
    required this.saving,
    required this.changed,
    required this.onDone,
    this.error,
  });

  /// The sheet sends the change itself (the month table); else it hands the result back.
  final bool saves;
  final bool saving;
  final bool changed;
  final VoidCallback onDone;

  /// Why the last save failed; `null` when there is nothing to show.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = this.error;
    final String label;
    if (!saves) {
      label = l10n.journalEntryDone;
    } else if (saving) {
      label = l10n.journalSaving;
    } else if (changed) {
      label = l10n.journalEntrySave;
    } else {
      label = l10n.journalNoChanges;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Text(
            error,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
        Row(
          children: [
            Expanded(
              flex: 2,
              child: AppButton(
                label: l10n.cancel,
                variant: AppButtonVariant.outline,
                onPressed: saving ? null : () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              flex: 3,
              child: AppButton(
                label: label,
                loading: saving,
                onPressed: saving || (saves && !changed) ? null : onDone,
              ),
            ),
          ],
        ),
        if (saves) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.journalCellSavedNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
