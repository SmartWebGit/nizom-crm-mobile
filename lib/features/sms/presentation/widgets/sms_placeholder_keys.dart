import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The labels a text may hold (`{full_name}`), as small keys named in words: a tap puts the label
/// into [controller] where the cursor is.
class SmsPlaceholderKeys extends StatelessWidget {
  const SmsPlaceholderKeys({
    super.key,
    required this.placeholders,
    required this.controller,
    required this.onInserted,
    this.enabled = true,
  });

  final List<String> placeholders;
  final TextEditingController controller;

  /// Called with the new text after a label went in.
  final ValueChanged<String> onInserted;
  final bool enabled;

  void _insert(String name) {
    final token = '{$name}';
    final text = controller.text;
    final selection = controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final next = text.replaceRange(start, end, token);
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    onInserted(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.smsTemplateInsertHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.s1h),
        Wrap(
          spacing: AppSpacing.s1h,
          runSpacing: AppSpacing.s1h,
          children: [
            for (final name in placeholders)
              AppButton(
                label: l10n.smsPlaceholder(name),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                expanded: false,
                onPressed: enabled ? () => _insert(name) : null,
              ),
          ],
        ),
      ],
    );
  }
}
