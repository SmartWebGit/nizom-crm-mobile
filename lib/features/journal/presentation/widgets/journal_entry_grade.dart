import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_exam_grade_field.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grade_header.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grade_keys.dart';

/// The grade block of the cell sheet: the hint above (what the grade is, or why there is none)
/// and the input, keys 0–10 at a regular lesson or a field with quick buttons at an exam.
class JournalEntryGrade extends StatelessWidget {
  const JournalEntryGrade({
    super.key,
    required this.type,
    required this.attendance,
    required this.grade,
    required this.maxGrade,
    required this.examController,
    required this.enabled,
    required this.onChanged,
    required this.onPick,
    this.savedGrade,
  });

  final LessonType type;

  /// The mark picked in the sheet: no grade without one, or when absent.
  final AttendanceStatus? attendance;
  final double? grade;

  /// 100 for an exam, 10 for other lessons (`LessonType.maxGrade`).
  final double maxGrade;
  final TextEditingController examController;

  /// The grade the cell had when the sheet opened.
  final double? savedGrade;
  final bool enabled;
  final ValueChanged<double?> onChanged;

  /// A quick button of the exam field was pressed.
  final ValueChanged<double> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalGradeHeader(
          type: type,
          attendance: attendance,
          grade: grade,
          showType: false,
        ),
        const SizedBox(height: AppSpacing.s1h),
        if (type == LessonType.regular)
          JournalGradeKeys(
            value: grade,
            max: maxGrade.toInt(),
            onChanged: enabled ? (value) => onChanged(value.toDouble()) : null,
          )
        else
          JournalExamGradeField(
            controller: examController,
            maxGrade: maxGrade,
            savedGrade: savedGrade,
            enabled: enabled,
            onChanged: onChanged,
            onPick: onPick,
          ),
      ],
    );
  }
}
