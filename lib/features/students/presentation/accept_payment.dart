import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/payment_student_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_top_up_sheet.dart';

/// "Accept a payment" from anywhere (the home, the search): first whose money it is, then the sum.
Future<void> acceptPayment(BuildContext context) async {
  final student = await PaymentStudentSheet.show(context);
  if (student == null || !context.mounted) return;
  await StudentTopUpSheet.show(
    context,
    studentId: student.id,
    studentName: student.fullName,
  );
}
