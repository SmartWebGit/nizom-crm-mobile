import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/guardian_relation_label.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

/// Whom to ring about the student: the student's own phone, then each parent's, each with the
/// phone button. A missing number reads "Not set".
class StaffStudentContactsCard extends StatelessWidget {
  const StaffStudentContactsCard({super.key, required this.student});

  final StudentProfileDetail student;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <(IconData, String, String?, ProfileFieldKind)>[
      (
        LucideIcons.user,
        l10n.staffStudentPhone,
        student.phone,
        ProfileFieldKind.phone,
      ),
      for (final guardian in student.guardians)
        (
          LucideIcons.users,
          guardianRelationLabel(l10n, guardian.relation),
          guardian.phoneNumber,
          ProfileFieldKind.guardianPhone,
        ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (icon, label, phone, kind)) in rows.indexed) ...[
            if (index > 0) const Divider(height: AppSpacing.s4h),
            Row(
              children: [
                ProfileIconTile(icon: icon),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: ProfileInfoRow(
                    label: label,
                    value: phone == null || phone.trim().isEmpty
                        ? null
                        : formatPhone(phone),
                    fieldKind: kind,
                  ),
                ),
                PhoneCallButton(phone: phone),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
