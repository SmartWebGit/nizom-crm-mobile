import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// "Lesson type": Regular · 0–10 / Exam · 0–100. A test or a practice counts as regular here: only
/// the scale of the grades is chosen.
class JournalLessonTypeSegment extends StatelessWidget {
  const JournalLessonTypeSegment({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final LessonType type;
  final ValueChanged<LessonType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exam = type == LessonType.exam;
    return AppLabeledField(
      label: l10n.journalLessonTypeField,
      child: AppSegmented<bool>(
        selected: exam,
        onChanged: (value) =>
            onChanged(value ? LessonType.exam : LessonType.regular),
        segments: [
          AppSegment(
            value: false,
            label:
                '${l10n.journalTypeRegular} · 0–${LessonType.regular.maxGrade.toInt()}',
          ),
          AppSegment(
            value: true,
            label:
                '${l10n.lessonTypeExam} · 0–${LessonType.exam.maxGrade.toInt()}',
          ),
        ],
      ),
    );
  }
}
