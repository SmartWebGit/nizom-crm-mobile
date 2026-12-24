import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

/// How to reach a person and who they are: the phone with the call button, the email, the address,
/// the gender and the birthday with the age. A missing value reads "Not set".
class PersonContactsCard extends StatelessWidget {
  const PersonContactsCard({
    super.key,
    this.phone,
    this.email,
    this.address,
    this.gender,
    this.birthday,
    this.showPhone = true,
    this.framed = true,
  });

  final String? phone;
  final String? email;
  final String? address;
  final Gender? gender;
  final DateTime? birthday;

  /// `false` where the phones stand elsewhere on the card (a student with the parents).
  final bool showPhone;

  /// `false` where the surface is already a card (the panel under folder tabs).
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final age = ageFromBirthday(birthday);
    final rows = <(IconData, String, String?, ProfileFieldKind)>[
      (LucideIcons.mail, l10n.fieldEmail, email, ProfileFieldKind.email),
      (
        LucideIcons.mapPin,
        l10n.fieldAddress,
        address,
        ProfileFieldKind.address,
      ),
      (
        LucideIcons.user,
        l10n.fieldGender,
        gender?.label(l10n),
        ProfileFieldKind.gender,
      ),
      (
        LucideIcons.cake,
        l10n.fieldBirthday,
        birthday == null
            ? null
            : [
                formatDate(birthday),
                if (age != null && age > 0) l10n.profileAgeYears(age),
              ].join(' · '),
        ProfileFieldKind.birthday,
      ),
    ];

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showPhone)
          Row(
            children: [
              const ProfileIconTile(icon: LucideIcons.phone),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: ProfileInfoRow(
                  label: l10n.fieldPhone,
                  value: phone == null ? null : formatPhone(phone),
                  fieldKind: ProfileFieldKind.phone,
                ),
              ),
              PhoneCallButton(phone: phone),
            ],
          ),
        for (final (index, (icon, label, value, kind)) in rows.indexed) ...[
          if (showPhone || index > 0) const Divider(height: AppSpacing.s4h),
          Row(
            children: [
              ProfileIconTile(icon: icon),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: ProfileInfoRow(
                  label: label,
                  value: value,
                  fieldKind: kind,
                ),
              ),
            ],
          ),
        ],
      ],
    );
    return framed
        ? AppCard(padding: const EdgeInsets.all(AppSpacing.s3), child: content)
        : content;
  }
}
