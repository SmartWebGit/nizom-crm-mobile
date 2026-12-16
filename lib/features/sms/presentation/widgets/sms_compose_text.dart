import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_segments.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_placeholder_keys.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The campaign's text with its SMS count and the labels this audience may use.
class SmsComposeText extends StatelessWidget {
  const SmsComposeText({
    super.key,
    required this.controller,
    required this.placeholders,
    required this.onChanged,
    this.enabled = true,
  });

  final TextEditingController controller;
  final List<String> placeholders;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: controller,
          label: l10n.smsTemplateText,
          hint: l10n.smsComposeTextHint,
          enabled: enabled,
          keyboardType: TextInputType.multiline,
          minLines: 3,
          maxLines: 8,
          onChanged: onChanged,
        ),
        const SizedBox(height: AppSpacing.s1h),
        Text(
          l10n.smsTemplateCounter(text.length, smsSegments(text)),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (placeholders.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s2),
          SmsPlaceholderKeys(
            placeholders: placeholders,
            controller: controller,
            enabled: enabled,
            onInserted: onChanged,
          ),
        ],
      ],
    );
  }
}
