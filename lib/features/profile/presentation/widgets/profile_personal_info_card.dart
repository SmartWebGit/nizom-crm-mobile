import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Personal details card for non-Student roles (P1-6, P1-8, P1-9, P0-3):
/// omits name & phone already shown in [ProfileHeader], hides `activeStatus` when active, hides
/// gender row when absent from `/User/me`, formats empty values as muted grammatical-gender-aware
/// placeholders, and makes the email row tappable with a chevron (`ChangeEmailSheet`).
class ProfilePersonalInfoCard extends StatelessWidget {
  const ProfilePersonalInfoCard({
    super.key,
    required this.profile,
    this.onChangeEmail,
  });

  final UserProfile profile;
  final VoidCallback? onChangeEmail;

  String? _birthdayWithAge(AppLocalizations l10n) {
    final birthDate = profile.dateOfBirth;
    if (birthDate == null) return null;
    final formatted = formatDate(birthDate);
    final age = profile.age ?? ageFromBirthday(birthDate);
    if (age == null || age <= 0) return formatted;
    return '$formatted (${l10n.profileAgeYears(age)})';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = profile.activeStatus;
    final showStatusException = status != null && status != GroupStatus.active;
    final birthdayText = _birthdayWithAge(l10n);
    final emailText = profile.email;
    final addressText = profile.address;
    final hasPhoneInHeader = (profile.phoneNumber ?? '').trim().isNotEmpty;
    final gender = profile.gender;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.profilePersonalInfoTitle,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showStatusException) ...[
                const SizedBox(width: AppSpacing.s2),
                StatusBadge(label: status.label(l10n), tone: status.tone),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          ProfileInfoRow(
            label: l10n.fieldBirthday,
            value: birthdayText,
            fieldKind: ProfileFieldKind.birthday,
          ),
          if (!hasPhoneInHeader) ...[
            const Divider(height: AppSpacing.s4),
            ProfileInfoRow(
              label: l10n.fieldPhone,
              value: null,
              fieldKind: ProfileFieldKind.phone,
            ),
          ],
          const Divider(height: AppSpacing.s4),
          InkWell(
            borderRadius: AppRadius.smBorder,
            onTap: onChangeEmail,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
              child: Row(
                children: [
                  Expanded(
                    child: ProfileInfoRow(
                      label: l10n.fieldEmail,
                      value: emailText,
                      fieldKind: ProfileFieldKind.email,
                    ),
                  ),
                  if (onChangeEmail != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: AppSpacing.s4),
          ProfileInfoRow(
            label: l10n.fieldAddress,
            value: addressText,
            fieldKind: ProfileFieldKind.address,
          ),
          if (gender != null) ...[
            const Divider(height: AppSpacing.s4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.fieldGender,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                GenderBadge(gender: gender),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
