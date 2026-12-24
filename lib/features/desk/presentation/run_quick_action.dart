import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_create_sheet.dart';
import 'package:nizom_crm_mobile/features/desk/domain/quick_action.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_form_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_form_sheet.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_form_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/accept_payment.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_form_sheet.dart';

/// Does [action]: a form opens as a sheet over the current screen, a screen is pushed on top, so
/// "Back" returns to where the person was.
Future<void> runQuickAction(BuildContext context, QuickAction action) async {
  switch (action) {
    case QuickAction.acceptPayment:
      await acceptPayment(context);
    case QuickAction.createStudent:
      await StudentFormSheet.create(context);
    case QuickAction.createCandidate:
      await CandidateCreateSheet.show(context);
    case QuickAction.createGroup:
      await GroupFormSheet.create(context);
    case QuickAction.createMentor:
      await MentorFormSheet.create(context);
    case QuickAction.createEmployee:
      await EmployeeFormSheet.create(context);
    case QuickAction.debtors ||
        QuickAction.cashFlow ||
        QuickAction.cashControl ||
        QuickAction.schedule ||
        QuickAction.reports ||
        QuickAction.sms:
      await context.push(action.path!);
  }
}
