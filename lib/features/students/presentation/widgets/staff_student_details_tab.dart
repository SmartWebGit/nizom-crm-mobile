import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_contacts_card.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_document_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// "Данные" of the staff's student card: who the student is, the login, since when they are in the
/// system, the branch and the document.
class StaffStudentDetailsTab extends ConsumerWidget {
  const StaffStudentDetailsTab({super.key, required this.student});

  final StudentProfileDetail student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final center = student.centerName;
    final registered = student.createdAt;
    const line = Divider(height: AppSpacing.s4h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PersonContactsCard(
          email: student.email,
          address: student.address,
          gender: student.gender,
          birthday: student.birthday,
          showPhone: false,
          framed: false,
        ),
        line,
        PersonFactsCard(
          framed: false,
          facts: [
            (
              icon: LucideIcons.keyRound,
              label: l10n.mentorLogin,
              value: student.username,
            ),
            (
              icon: LucideIcons.calendarPlus,
              label: l10n.studentRegistered,
              value: registered == null ? null : formatDate(registered),
            ),
            // Without a name in the answer "Not set" would be untrue.
            if (center != null)
              (
                icon: LucideIcons.building2,
                label: l10n.fieldCenter,
                value: center,
              ),
          ],
        ),
        if (student.username != null && student.username!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: l10n.profileCopyLogin,
              icon: LucideIcons.copy,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.small,
              expanded: false,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: student.username!));
                ScaffoldMessenger.of(context)
                    .showSuccess(l10n.profileLoginCopied);
              },
            ),
          ),
        ],
        // The server refuses the document to a mentor.
        if (ref.watch(currentRoleProvider) != Role.mentor) ...[
          line,
          StaffStudentDocumentRow(student: student),
        ],
      ],
    );
  }
}
