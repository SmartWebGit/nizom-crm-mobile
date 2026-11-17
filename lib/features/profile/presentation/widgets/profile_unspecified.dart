import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';

/// Semantic field kinds used to choose the single grammatically-correct "Not specified" variant
/// across all profile cards and KPI tiles.
enum ProfileFieldKind {
  rating,
  averageGrade,
  attendance,
  toPay,
  walletBalance,
  fullName,
  username,
  phone,
  email,
  birthday,
  address,
  gender,
  registeredAt,
  guardianPhone,
}

/// Single place choosing neuter / masculine / feminine "Not specified" by [ProfileFieldKind].
String profileUnspecifiedLabel(AppLocalizations l10n, ProfileFieldKind kind) {
  return switch (kind) {
    ProfileFieldKind.rating ||
    ProfileFieldKind.averageGrade ||
    ProfileFieldKind.walletBalance ||
    ProfileFieldKind.username ||
    ProfileFieldKind.phone ||
    ProfileFieldKind.address ||
    ProfileFieldKind.gender => l10n.notSpecifiedMasculine,
    ProfileFieldKind.attendance ||
    ProfileFieldKind.email ||
    ProfileFieldKind.birthday => l10n.notSpecifiedFeminine,
    ProfileFieldKind.toPay ||
    ProfileFieldKind.fullName ||
    ProfileFieldKind.registeredAt ||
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

/// Profile KPI tile wrapping [MetricCard] when [value] is present and rendering a muted small
/// placeholder inside the same card geometry when missing (never large headline text).
class ProfileKpiTile extends StatelessWidget {
  const ProfileKpiTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.fieldKind = ProfileFieldKind.toPay,
    this.onTap,
  });

  final String label;
  final String? value;
  final IconData? icon;
  final ProfileFieldKind fieldKind;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return MetricCard(label: label, value: trimmed, icon: icon, onTap: onTap);
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: ProfileMutedPlaceholder(kind: fieldKind)),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.s2),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: AppRadius.mdBorder,
                  ),
                  child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
