import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/student_sms_block.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_details_tab.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_payment_tab.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_study_tab.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

enum _StudentTab { study, payment, details, sms }

/// The parts of the staff's student card as folder tabs, the web's columns and tabs in one row: the
/// studies, the payment (not for a mentor), the details, and the SMS for those who see them. A tab
/// opened once stays as it was left.
class StaffStudentTabs extends ConsumerStatefulWidget {
  const StaffStudentTabs({
    super.key,
    required this.student,
    required this.seesMoney,
  });

  final StudentProfileDetail student;
  final bool seesMoney;

  @override
  ConsumerState<StaffStudentTabs> createState() => _StaffStudentTabsState();
}

class _StaffStudentTabsState extends ConsumerState<StaffStudentTabs> {
  _StudentTab _tab = _StudentTab.study;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final student = widget.student;
    return FolderTabs<_StudentTab>.kept(
      tabs: [
        FolderTab(value: _StudentTab.study, label: l10n.profileSectionStudy),
        if (widget.seesMoney)
          FolderTab(value: _StudentTab.payment, label: l10n.studentTabPayment),
        FolderTab(value: _StudentTab.details, label: l10n.studentTabDetails),
        if (can(ref.watch(currentRoleProvider), AppAction.studentsSmsView))
          FolderTab(value: _StudentTab.sms, label: l10n.studentTabSms),
      ],
      selected: _tab,
      onChanged: (tab) => setState(() => _tab = tab),
      builder: (tab) => Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: switch (tab) {
          _StudentTab.study => StaffStudentStudyTab(studentId: student.id),
          _StudentTab.payment => StaffStudentPaymentTab(studentId: student.id),
          _StudentTab.details => StaffStudentDetailsTab(student: student),
          _StudentTab.sms => StudentSmsBlock(studentId: student.id),
        },
      ),
    );
  }
}
