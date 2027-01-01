import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// A filter of numbers «from — to» (age, debt, attendance %): `{ min, max }`, either end may be
/// empty.
class ReportNumberRangeField extends StatefulWidget {
  const ReportNumberRangeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final Map<String, Object?>? value;
  final ValueChanged<Map<String, Object?>> onChanged;

  @override
  State<ReportNumberRangeField> createState() => _ReportNumberRangeFieldState();
}

class _ReportNumberRangeFieldState extends State<ReportNumberRangeField> {
  late final _min = TextEditingController(text: _text('min'));
  late final _max = TextEditingController(text: _text('max'));

  String _text(String end) {
    final number = looseNum(widget.value?[end]);
    return number == null ? '' : formatAmountInput(number);
  }

  void _changed() {
    setState(() {});
    widget.onChanged({
      'min': parseAmountInput(_min.text),
      'max': parseAmountInput(_max.text),
    });
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool hasError = false,
  }) => AppTextField(
    controller: controller,
    label: label,
    hasError: hasError,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [const AmountInputFormatter()],
    onChanged: (_) => _changed(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final minVal = parseAmountInput(_min.text);
    final maxVal = parseAmountInput(_max.text);
    final invalidOrder = minVal != null && maxVal != null && minVal > maxVal;
    return AppLabeledField(
      label: widget.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _field(_min, l10n.reportsMin, hasError: invalidOrder),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: _field(_max, l10n.reportsMax, hasError: invalidOrder),
              ),
            ],
          ),
          if (invalidOrder) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              l10n.reportsRangeOrderError,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.appColors.errorText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
