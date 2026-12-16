import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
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
    return number == null ? '' : '$number';
  }

  void _changed() => widget.onChanged({
    'min': num.tryParse(_min.text.trim().replaceAll(',', '.')),
    'max': num.tryParse(_max.text.trim().replaceAll(',', '.')),
  });

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label) => AppTextField(
    controller: controller,
    label: label,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    onChanged: (_) => _changed(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppLabeledField(
      label: widget.label,
      child: Row(
        children: [
          Expanded(child: _field(_min, l10n.reportsMin)),
          const SizedBox(width: AppSpacing.s2),
          Expanded(child: _field(_max, l10n.reportsMax)),
        ],
      ),
    );
  }
}
