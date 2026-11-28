import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_personal_info_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// "Personal details" in a sheet: phone, birthday, email, address, gender.
class ProfilePersonalInfoSheet extends StatelessWidget {
  const ProfilePersonalInfoSheet({super.key, required this.profile});

  final UserProfile profile;

  static Future<void> show(BuildContext context, UserProfile profile) {
    return showAppSheet<void>(
      context,
      builder: (_) => ProfilePersonalInfoSheet(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          0,
          AppSpacing.s4,
          AppSpacing.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(title: context.l10n.profilePersonalInfoTitle),
            const SizedBox(height: AppSpacing.s3),
            ProfilePersonalInfoCard(profile: profile),
          ],
        ),
      ),
    );
  }
}
