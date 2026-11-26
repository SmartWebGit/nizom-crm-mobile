import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/comment_category.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import 'journal_grade_keys.dart';

/// The fields of one student in the student sheet: the grade (keys 0–10, or a field 0–100 at an
/// exam), bonus points 0–30 with a stepper, the comment and its category. Each change goes to the
/// lesson's draft at once.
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

  static const int maxBonus = 30;

  @override
  ConsumerState<JournalStudentFields> createState() =>
      _JournalStudentFieldsState();
}

class _JournalStudentFieldsState extends ConsumerState<JournalStudentFields> {
  late final JournalLessonKey _key = (
    groupId: widget.groupId,
    lessonId: widget.day.lessonId,
  );
  late final TextEditingController _comment;
  late final TextEditingController _examGrade;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(journalDraftProvider(_key));
    _comment = TextEditingController(
      text: draft.commentOf(widget.student) ?? '',
    );
    _examGrade = TextEditingController(
      text: _format(draft.gradeOf(widget.student)),
    );
  }

  @override
  void dispose() {
    _comment.dispose();
    _examGrade.dispose();
    super.dispose();
  }

  static String _format(double? value) {
    if (value == null) return '';
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  int get _entryId => widget.student.entryId!;

  JournalDraftNotifier get _notifier =>
      ref.read(journalDraftProvider(_key).notifier);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(journalDraftProvider(_key));
    final student = widget.student;
    final attendance = draft.attendanceOf(student);
    final gradeEnabled =
        attendance != null && attendance != AttendanceStatus.absent;
    final type = draft.lessonType ?? widget.day.type;
    final max = type.maxGrade.toInt();
    final bonus = (draft.bonusOf(student) ?? 0).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (type == LessonType.exam)
          AppTextField(
            controller: _examGrade,
            label: l10n.gradeLabel,
            hint: '0–$max',
            enabled: gradeEnabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              final number = _parse(text);
              return number == null || number < 0 || number > max
                  ? l10n.journalNumberRange(0, max)
                  : null;
            },
            onChanged: (value) {
              final number = _parse(value);
              if (number != null && number >= 0 && number <= max) {
                _notifier.setEntryDetails(_entryId, grade: number);
              }
            },
          )
        else
          AppLabeledField(
            label: l10n.gradeLabel,
            enabled: gradeEnabled,
            child: JournalGradeKeys(
              value: draft.gradeOf(student),
              max: max,
              onChanged: gradeEnabled
                  ? (grade) => _notifier.setEntryDetails(
                      _entryId,
                      grade: grade.toDouble(),
                    )
                  : null,
            ),
          ),
        if (!gradeEnabled) ...[
          const SizedBox(height: AppSpacing.s1h),
          Text(
            l10n.journalGradeAbsentNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        AppLabeledField(
          label: l10n.journalEntryBonus,
          enabled: gradeEnabled,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppStepper(
              value: bonus,
              max: JournalStudentFields.maxBonus,
              onChanged: gradeEnabled
                  ? (value) => _notifier.setEntryDetails(
                      _entryId,
                      bonusPoints: value.toDouble(),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          controller: _comment,
          label: l10n.journalEntryComment,
          hint: l10n.journalEntryCommentHint,
          minLines: 2,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          // The API cannot clear a comment, so an emptied field changes nothing.
          onChanged: (value) {
            final text = value.trim();
            if (text.isNotEmpty) {
              _notifier.setEntryDetails(_entryId, comment: text);
            }
          },
        ),
        const SizedBox(height: AppSpacing.s3),
        AppChoiceChips<CommentCategory>(
          label: l10n.journalEntryCategory,
          value: draft.categoryOf(student),
          options: [
            for (final category in CommentCategory.values)
              AppSelectOption(value: category, label: category.label(l10n)),
          ],
          onChanged: (category) =>
              _notifier.setEntryDetails(_entryId, category: category),
        ),
      ],
    );
  }
}
