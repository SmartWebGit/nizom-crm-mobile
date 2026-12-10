import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The student's parents in the details sheet: who each one is and their phone, with the same icon
/// rows as the personal details above. No guardians: one muted line says so.
class StudentGuardiansCard extends StatelessWidget {
  const StudentGuardiansCard({super.key, required this.guardians});

  final List<StudentGuardian> guardians;

  static String _relationLabel(AppLocalizations l10n, String relation) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: guardians.isEmpty
          ? Text(
              l10n.studentNoGuardians,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, guardian) in guardians.indexed) ...[
                  if (index > 0) const Divider(height: AppSpacing.s4h),
                  Row(
                    children: [
                      const ProfileIconTile(icon: LucideIcons.phone),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: ProfileInfoRow(
                          label: _relationLabel(l10n, guardian.relation),
                          value: formatPhone(guardian.phoneNumber),
                          fieldKind: ProfileFieldKind.guardianPhone,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
