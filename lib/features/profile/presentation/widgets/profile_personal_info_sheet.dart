import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_personal_info_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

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
    return AppSheetFrame(
      title: context.l10n.profilePersonalInfoTitle,
      subtitle: context.l10n.profilePersonalInfoSubtitle,
      child: ProfilePersonalInfoCard(profile: profile),
    );
  }
}
