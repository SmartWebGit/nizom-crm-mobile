import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_personal_info_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_guardians_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A student's "Personal details": the same rows as everyone's (phone, birthday, email, address,
/// gender), then the parents' phones from the student's card. The parents load on their own: a
/// failure shows its "Retry" under the details.
class StudentPersonalInfoSheet extends ConsumerWidget {
  const StudentPersonalInfoSheet({super.key, required this.profile});

  final UserProfile profile;

  static Future<void> show(BuildContext context, UserProfile profile) {
    return showAppSheet<void>(
      context,
      builder: (_) => StudentPersonalInfoSheet(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = profile.id;

    return AppSheetFrame(
      title: l10n.studentProfileAndGuardiansTitle,
      subtitle: l10n.profilePersonalInfoSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfilePersonalInfoCard(profile: profile),
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.studentGuardiansTitle),
          const SizedBox(height: AppSpacing.s2),
          AsyncBlock<StudentProfileDetail>(
            value: ref.watch(studentDetailProvider(id)),
            onRetry: () => ref.invalidate(studentDetailProvider(id)),
            loading: const ProfileBlockSkeleton(lines: 2),
            data: (student) =>
                StudentGuardiansCard(guardians: student.guardians),
          ),
        ],
      ),
    );
  }
}
