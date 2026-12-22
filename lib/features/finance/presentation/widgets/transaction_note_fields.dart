import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/transaction_draft.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The free texts of a manual income or expense: what it was for, a note and a document number.
class TransactionNoteFields extends StatelessWidget {
  const TransactionNoteFields({
    super.key,
    required this.income,
    required this.description,
    required this.notes,
    required this.reference,
    required this.enabled,
    required this.onChanged,
  });

  final bool income;
  final TextEditingController description;
  final TextEditingController notes;
  final TextEditingController reference;
  final bool enabled;

  /// Any of the three was edited.
  final VoidCallback onChanged;

  Widget _field(
    TextEditingController controller,
    String label,
    String hint, {
    int maxLength = TransactionDraft.maxTextLength,
    int maxLines = 1,
  }) => AppTextField(
    controller: controller,
    label: label,
    hint: hint,
    enabled: enabled,
    maxLines: maxLines,
    inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
    onChanged: (_) => onChanged(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s4);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          description,
          l10n.txDescriptionLabel,
          income ? l10n.txIncomeDescriptionHint : l10n.txExpenseDescriptionHint,
          maxLines: 2,
        ),
        gap,
        _field(notes, l10n.txNotesLabel, l10n.fieldOptional),
        gap,
        _field(
          reference,
          l10n.txReferenceLabel,
          l10n.txReferenceHint,
          maxLength: TransactionDraft.maxReferenceLength,
        ),
      ],
    );
  }
}
