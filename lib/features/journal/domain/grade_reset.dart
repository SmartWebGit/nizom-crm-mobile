import 'package:nizom_crm_mobile/core/network/api_exception.dart';

/// `code` of the 409 answer "the lesson stops being an exam and its grades would be reset"
/// (`nizom-docs/api/journal.md`, "Шкала оценок"). It is a question, not a ban: nothing was saved, and
/// the same request with `confirmGradeReset: true` goes through. The answer's message is ready text
/// with the number of grades.
const String gradeResetCode = 'LESSON_GRADES_RESET';

extension GradeResetOnApiException on ApiException {
  /// Other 409s of the same request (a busy teacher, a closed payroll month) are told by their code.
  bool get asksGradeReset => statusCode == 409 && code == gradeResetCode;
}
