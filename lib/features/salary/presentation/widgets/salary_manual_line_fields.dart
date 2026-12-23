import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_pill.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// What only a line of one's own has in the correction form: its title, with the branch's usual
/// ones to pick from, and whether it adds money or takes it off.
class SalaryManualLineFields extends ConsumerWidget {
  const SalaryManualLineFields({
    super.key,
    required this.title,
    required this.takesOff,
    required this.enabled,
    required this.onTitleChanged,
    required this.onSignChanged,
  });

  final TextEditingController title;
  final bool takesOff;
  final bool enabled;

  /// Typed or picked from the usual ones; [title] already holds it.
  final VoidCallback onTitleChanged;
  final ValueChanged<bool> onSignChanged;

  /// The server's limit.
  static const _maxTitle = 100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final usual = ref.watch(manualLineTitlesProvider).value ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: title,
          label: l10n.salaryManualTitle,
          hint: l10n.salaryManualTitleHint,
          enabled: enabled,
          inputFormatters: [LengthLimitingTextInputFormatter(_maxTitle)],
          onChanged: (_) => onTitleChanged(),
          validator: (value) => (value ?? '').trim().isEmpty
              ? l10n.salaryManualTitleMissing
              : null,
        ),
        if (usual.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final item in usual)
                AppChoicePill(
                  label: item,
                  selected: item == title.text.trim(),
                  onTap: enabled
                      ? () {
                          title.text = item;
                          onTitleChanged();
                        }
                      : null,
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.s3),
        AppSegmented<bool>(
          segments: [
            AppSegment(value: false, label: l10n.salaryManualPlus),
            AppSegment(value: true, label: l10n.salaryManualMinus),
          ],
          selected: takesOff,
          onChanged: (value) {
            if (enabled) onSignChanged(value);
          },
        ),
        const SizedBox(height: AppSpacing.s1),
        AppFormHint(
          takesOff ? l10n.salaryManualMinusHint : l10n.salaryManualPlusHint,
        ),
      ],
    );
  }
}
