import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The grade of an exam (0–100): a number field and quick buttons 100 / 90 / 80. The field checks
/// the range only for what the person typed: a value that was already there (an old grade above
/// the current scale) is left alone.
class JournalExamGradeField extends StatelessWidget {
  const JournalExamGradeField({
    super.key,
    required this.controller,
    required this.maxGrade,
    required this.enabled,
    required this.onChanged,
    required this.onPick,
    this.savedGrade,
  });

  final TextEditingController controller;

  /// The top of the scale (100 for an exam).
  final double maxGrade;

  /// The grade the cell had when the sheet opened.
  final double? savedGrade;
  final bool enabled;

  /// The typed value; `null` for an empty or unreadable field.
  final ValueChanged<double?> onChanged;

  /// A quick button was pressed.
  final ValueChanged<double> onPick;

  static const List<int> quickScores = [100, 90, 80];

  /// `null` for an empty field. A comma is accepted as the decimal separator.
  static double? parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  String? _check(BuildContext context, String? value) {
    if (!enabled) return null;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = parse(text);
    if (number != null && number == savedGrade) return null;
    if (number == null || number < 0 || number > maxGrade) {
      return context.l10n.journalNumberRange(0, maxGrade.toInt());
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final max = maxGrade.toInt();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: AppTextField(
            controller: controller,
            label: '0–$max',
            labelAbove: false,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) => _check(context, value),
            onChanged: (value) => onChanged(parse(value)),
          ),
        ),
        for (final score in quickScores) ...[
          const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: AppButton(
              label: '$score',
              size: AppButtonSize.medium,
              variant: AppButtonVariant.outline,
              onPressed: enabled ? () => onPick(score.toDouble()) : null,
            ),
          ),
        ],
      ],
    );
  }
}
