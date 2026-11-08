import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

class ProfileDetailsCard extends StatelessWidget {
  const ProfileDetailsCard({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      InfoItem(label: l10n.fieldPhone, value: profile.phoneNumber),
      InfoItem(label: l10n.fieldEmail, value: profile.email),
      InfoItem(label: l10n.fieldAddress, value: profile.address),
      InfoItem(
        label: l10n.fieldBirthday,
        value: profile.dateOfBirth == null
            ? null
            : formatDate(profile.dateOfBirth),
      ),
      InfoItem(label: l10n.fieldCenter, value: profile.centerName),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s4),
            items[i],
          ],
        ],
      ),
    );
  }
}
