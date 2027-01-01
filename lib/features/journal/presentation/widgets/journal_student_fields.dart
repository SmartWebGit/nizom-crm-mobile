import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_bonus_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grade_header.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grade_keys.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_score_pad.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

/// The fields of one student in the student sheet (DESIGN.md, "Шторка «Ученик на уроке»"): the
/// grade (keys 0–10, or the score pad 0–100 at an exam), bonus points 0–30 in one line, the comment,
/// and its category once there is a comment. Each change goes to the lesson's draft at once.
///
/// The grade and the bonus are off for an absent or not marked student (the web does the same):
/// only the comment can be written. Give it a key by cell, so another student starts with his own
/// text.
class JournalStudentFields extends ConsumerStatefulWidget {
  const JournalStudentFields({
    super.key,
    required this.groupId,
    required this.day,
    required this.student,
  });

  final int groupId;
  final JournalDay day;
  final JournalStudentEntry student;

  @override
  ConsumerState<JournalStudentFields> createState() =>
      _JournalStudentFieldsState();
}

class _JournalStudentFieldsState extends ConsumerState<JournalStudentFields> {
  late final JournalLessonKey _key = (
    groupId: widget.groupId,
    lessonId: widget.day.lessonId,
  );
  late final TextEditingController _comment = TextEditingController(
    text: ref.read(journalDraftProvider(_key)).commentOf(widget.student) ?? '',
  );

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  int get _entryId => widget.student.entryId!;

  JournalDraftNotifier get _notifier =>
      ref.read(journalDraftProvider(_key).notifier);

  void _setGrade(double grade) =>
      _notifier.setEntryDetails(_entryId, grade: grade);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(journalDraftProvider(_key));
    final student = widget.student;
    final attendance = draft.attendanceOf(student);
    final gradeEnabled = attendance.allowsGrade;
    final type = draft.lessonType ?? widget.day.type;
    final max = type.maxGrade.toInt();
    final grade = draft.gradeOf(student);
    final bonus = (draft.bonusOf(student) ?? 0).round();
    final category = draft.categoryOf(student);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalGradeHeader(type: type, attendance: attendance, grade: grade),
        const SizedBox(height: AppSpacing.s1h),
        if (type == LessonType.exam)
          JournalScorePad(
            value: grade,
            max: max,
            onChanged: gradeEnabled ? _setGrade : null,
          )
        else
          JournalGradeKeys(
            value: grade,
            max: max,
            onChanged: gradeEnabled
                ? (picked) => _setGrade(picked.toDouble())
                : null,
          ),
        const SizedBox(height: AppSpacing.s3),
        JournalBonusRow(
          value: bonus,
          onChanged: gradeEnabled
              ? (value) => _notifier.setEntryDetails(
                  _entryId,
                  bonusPoints: value.toDouble(),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.s3),
        AppTextField(
          controller: _comment,
          label: l10n.journalCommentStudentHint,
          labelAbove: false,
          minLines: 1,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          // The API cannot clear a saved comment, so erasing to empty drops the unsaved draft edit
          // (and its category too when no saved comment existed) rather than sending stale text.
          onChanged: (value) {
            final text = value.trim();
            if (text.isNotEmpty) {
              _notifier.setEntryDetails(_entryId, comment: text);
            } else {
              _notifier.clearDraftComment(
                _entryId,
                dropCategory: widget.student.comment == null,
              );
            }
          },
        ),
        // The category belongs to a comment: without one there is nothing to sort.
        if (draft.commentOf(student) != null || category != null) ...[
          const SizedBox(height: AppSpacing.s3),
          AppChoiceChips<CommentCategory>(
            label: l10n.journalEntryCategory,
            value: category,
            options: [
              for (final item in CommentCategory.values)
                AppSelectOption(value: item, label: item.label(l10n)),
            ],
            onChanged: (value) =>
                _notifier.setEntryDetails(_entryId, category: value),
          ),
        ],
      ],
    );
  }
}
