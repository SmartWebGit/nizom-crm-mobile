import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_field_decoration.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';

/// The face of a field that opens a picker on tap (a date, a time): label above, the value inside,
/// an icon on the right. It holds no state and picks nothing itself: [AppDatePickerField] and
/// [AppTimePickerField] pass [onTap] that opens their own dialog.
///
/// Empty ([text] is `null` or empty) it shows [hint] as the placeholder.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.text,
    this.hint,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final IconData icon;

  /// What the field shows; `null` or empty means "nothing picked yet".
  final String? text;
  final String? hint;
  final String? errorText;

  /// Opens the picker. Not called while the field is disabled.
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;

    final field = InkWell(
      borderRadius: AppRadius.mdBorder,
      onTap: enabled ? onTap : null,
      child: InputDecorator(
        isEmpty: (text ?? '').isEmpty,
        decoration: appFieldDecoration(
          context,
          hint: hint,
          errorText: errorText,
          enabled: enabled,
          suffixIcon: Icon(icon),
        ),
        child: Text(
          text ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
        ),
      ),
    );

    return AppLabeledField(label: label, enabled: enabled, child: field);
  }
}
