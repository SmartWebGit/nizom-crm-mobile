import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// "Reason" of a salary form: the server wants one for the history, up to 500 characters.
class SalaryReasonField extends StatelessWidget {
  const SalaryReasonField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppTextField(
      controller: controller,
      label: l10n.salaryReasonLabel,
      hint: l10n.salaryReasonHint,
      enabled: enabled,
      minLines: 2,
      maxLines: 4,
      inputFormatters: [LengthLimitingTextInputFormatter(500)],
      onChanged: (_) => onChanged(),
      validator: (value) =>
          (value ?? '').trim().isEmpty ? l10n.salaryReasonMissing : null,
    );
  }
}
