import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Semantic field kinds used to choose the single grammatically-correct "Not specified" variant
/// across the profile cards.
enum ProfileFieldKind {
  walletBalance,
  phone,
  email,
  birthday,
  address,
  gender,
  guardianPhone,
}

/// Single place choosing neuter / masculine / feminine "Not specified" by [ProfileFieldKind].
String profileUnspecifiedLabel(AppLocalizations l10n, ProfileFieldKind kind) {
  return switch (kind) {
    ProfileFieldKind.walletBalance ||
    ProfileFieldKind.phone ||
    ProfileFieldKind.email ||
    ProfileFieldKind.address ||
    ProfileFieldKind.gender => l10n.notSpecifiedMasculine,
    ProfileFieldKind.birthday => l10n.notSpecifiedFeminine,
    ProfileFieldKind.guardianPhone => l10n.notSpecified,
  };
}

/// Muted, regular-weight, small placeholder text (`DESIGN.md`: «Не указано»: мелко, приглушённо,
/// не жирным как значение; род согласовать).
class ProfileMutedPlaceholder extends StatelessWidget {
  const ProfileMutedPlaceholder({super.key, required this.kind});

  final ProfileFieldKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Text(
      profileUnspecifiedLabel(l10n, kind),
      style: theme.textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w400,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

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
