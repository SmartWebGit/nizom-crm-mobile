import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';

/// "Profile and guardians": phone (unless the header shows it), email (opens the change when
/// [onChangeEmail] is set), birthday with age, gender, address, and the guardians' phones.
class StudentDetailsCard extends StatelessWidget {
  const StudentDetailsCard({
    super.key,
    required this.student,
    this.headerHasPhone = false,
    this.fallbackEmail,
    this.onChangeEmail,
  });

  final StudentProfileDetail student;

  /// The header above already shows the phone, so the card does not repeat it.
  final bool headerHasPhone;

  /// The account's email, for a student card without one.
  final String? fallbackEmail;
  final VoidCallback? onChangeEmail;

  static String _guardianLabel(AppLocalizations l10n, String relation) {
    return switch (relation.toLowerCase()) {
      'father' => l10n.guardianFather,
      'mother' => l10n.guardianMother,
      'grandfather' => l10n.guardianGrandfather,
      'grandmother' => l10n.guardianGrandmother,
      'brother' => l10n.guardianBrother,
      'sister' => l10n.guardianSister,
      'uncle' => l10n.guardianUncle,
      'aunt' => l10n.guardianAunt,
      _ => l10n.guardianOther,
    };
  }

  static String? _birthdayWithAge(AppLocalizations l10n, DateTime? birthday) {
    if (birthday == null) return null;
    final formatted = formatDate(birthday);
    final age = ageFromBirthday(birthday);
    if (age == null || age <= 0) return formatted;
    return '$formatted (${l10n.profileAgeYears(age)})';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final emailValue = student.email ?? fallbackEmail;
    final guardians = student.guardians;
    final studentPhone = formatPhone(student.phone);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.studentProfileAndGuardiansTitle,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s3),
          if (!headerHasPhone) ...[
            ProfileInfoRow(
              label: l10n.fieldPhone,
              value: studentPhone.isNotEmpty ? studentPhone : null,
              fieldKind: ProfileFieldKind.phone,
            ),
            const Divider(height: AppSpacing.s4),
          ],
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
                      value: emailValue,
                      fieldKind: ProfileFieldKind.email,
                    ),
                  ),
                  if (onChangeEmail != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Icon(
                      LucideIcons.chevronRight,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: AppSpacing.s4),
          ProfileInfoRow(
            label: l10n.fieldBirthday,
            value: _birthdayWithAge(l10n, student.birthday),
            fieldKind: ProfileFieldKind.birthday,
          ),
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
              if (student.gender != null)
                GenderBadge(gender: student.gender)
              else
                const ProfileMutedPlaceholder(kind: ProfileFieldKind.gender),
            ],
          ),
          const Divider(height: AppSpacing.s4),
          ProfileInfoRow(
            label: l10n.fieldAddress,
            value: student.address,
            fieldKind: ProfileFieldKind.address,
          ),
          const Divider(height: AppSpacing.s5),
          Text(l10n.studentContactsTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.s2),
          if (guardians.isEmpty)
            Text(
              l10n.studentNoGuardians,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            for (var i = 0; i < guardians.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.s4),
              ProfileInfoRow(
                label: _guardianLabel(l10n, guardians[i].relation),
                value: formatPhone(guardians[i].phoneNumber),
                fieldKind: ProfileFieldKind.guardianPhone,
              ),
            ],
        ],
      ),
    );
  }
}
