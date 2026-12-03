import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A caption over a value, for a person who cannot edit. An empty value reads "Not specified".
class JournalReadOnlyText extends StatelessWidget {
  const JournalReadOnlyText({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          text ?? context.l10n.notSpecified,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: text == null ? scheme.onSurfaceVariant : null,
          ),
        ),
      ],
    );
  }
}
