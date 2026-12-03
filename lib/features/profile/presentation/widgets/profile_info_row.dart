import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';

/// Key/value row used across profile details cards; delegates missing values to
/// [ProfileMutedPlaceholder].
class ProfileInfoRow extends StatelessWidget {
  const ProfileInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.fieldKind,
  });

  final String label;
  final String? value;
  final ProfileFieldKind fieldKind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trimmed = value?.trim();
    final hasValue = trimmed != null && trimmed.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        if (hasValue)
          Text(
            trimmed,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          )
        else
          ProfileMutedPlaceholder(kind: fieldKind),
      ],
    );
  }
}
