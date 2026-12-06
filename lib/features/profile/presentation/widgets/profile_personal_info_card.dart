import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Personal details: phone, birthday, email, address, gender, each with its icon. Hides
/// `activeStatus` when active and the gender row when `/User/me` has none; empty values are muted
/// placeholders. The title belongs to the sheet around it.
class ProfilePersonalInfoCard extends StatelessWidget {
  const ProfilePersonalInfoCard({super.key, required this.profile});

  final UserProfile profile;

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
    final status = profile.activeStatus;
    final phone = formatPhone(profile.phoneNumber);
    final gender = profile.gender;

    final rows = <(IconData, Widget)>[
      (
        LucideIcons.phone,
        ProfileInfoRow(
          label: l10n.fieldPhone,
          value: phone.isEmpty ? null : phone,
          fieldKind: ProfileFieldKind.phone,
        ),
      ),
      (
        LucideIcons.cake,
        ProfileInfoRow(
          label: l10n.fieldBirthday,
          value: _birthdayWithAge(l10n),
          fieldKind: ProfileFieldKind.birthday,
        ),
      ),
      (
        LucideIcons.mail,
        ProfileInfoRow(
          label: l10n.fieldEmail,
          value: profile.email,
          fieldKind: ProfileFieldKind.email,
        ),
      ),
      (
        LucideIcons.mapPin,
        ProfileInfoRow(
          label: l10n.fieldAddress,
          value: profile.address,
          fieldKind: ProfileFieldKind.address,
        ),
      ),
      if (gender != null)
        (
          LucideIcons.user,
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.fieldGender,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              GenderBadge(gender: gender),
            ],
          ),
        ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status != null && status != GroupStatus.active) ...[
            StatusBadge(label: status.label(l10n), tone: status.tone),
            const SizedBox(height: AppSpacing.s3),
          ],
          for (final (index, (icon, row)) in rows.indexed) ...[
            if (index > 0) const Divider(height: AppSpacing.s4h),
            Row(
              children: [
                ProfileIconTile(icon: icon),
                const SizedBox(width: AppSpacing.s3),
                Expanded(child: row),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
