import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

import 'journal_lesson_status_block.dart';
import 'journal_mentor_picker.dart';
import 'journal_save.dart';

/// What the lesson sheet asks its caller to do after it closed. A sheet cannot open over a sheet,
/// so "+ Extra lesson" and "Cancel the lesson" (which may ask for a reason in its own sheet) close
/// this one and the caller goes on.
enum JournalLessonSheetResult { addLesson, cancelLesson }

/// The sheet "Lesson" (DESIGN.md, "Шторка «Урок»"): the lesson type as a segment (Regular · 0–10 /
/// Exam · 0–100), the topic (an empty one says so) and the homework, the teacher of the lesson,
/// its status with "mark by hand", "+ Extra lesson" and "Cancel the lesson", and "Save" pinned at
/// the bottom.
///
/// The fields write to the lesson's draft as they change, the same draft as the rows of the day:
/// closing the sheet with "×" keeps them unsaved on the journal, "Save" sends everything at once.
/// Without the right to edit the sheet shows the lesson as text.
class JournalLessonSheet extends ConsumerStatefulWidget {
  const JournalLessonSheet({
    super.key,
    required this.groupId,
    required this.day,
  });

  final int groupId;
  final JournalDay day;

  /// The API takes up to 1000 characters in the topic and in the homework.
  static const int maxTextLength = 1000;

  static Future<JournalLessonSheetResult?> show(
    BuildContext context, {
    required int groupId,
    required JournalDay day,
  }) {
    return showAppSheet<JournalLessonSheetResult>(
      context,
      builder: (_) => JournalLessonSheet(groupId: groupId, day: day),
    );
  }

  @override
  ConsumerState<JournalLessonSheet> createState() => _JournalLessonSheetState();
}

class _JournalLessonSheetState extends ConsumerState<JournalLessonSheet> {
  late final JournalLessonKey _key = (
    groupId: widget.groupId,
    lessonId: widget.day.lessonId,
  );

  late final TextEditingController _topic;
  late final TextEditingController _homework;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(journalDraftProvider(_key));
    _topic = TextEditingController(text: draft.topic ?? widget.day.topic ?? '');
    _homework = TextEditingController(
      text: draft.homework ?? widget.day.homework ?? '',
    );
  }

  @override
  void dispose() {
    _topic.dispose();
    _homework.dispose();
    super.dispose();
  }

  JournalDraftNotifier get _notifier =>
      ref.read(journalDraftProvider(_key).notifier);

  /// Switching between the regular scale and the exam changes the scale of the grades, so it always
  /// asks first; with grades already on the lesson the question says how many will be reset.
  Future<void> _pickType(JournalDay day, LessonType target) async {
    final l10n = context.l10n;
    final draft = ref.read(journalDraftProvider(_key));
    final current = draft.lessonType ?? day.type;
    final isExam = current == LessonType.exam;
    if ((target == LessonType.exam) == isExam) return;

    final gradedCount = day.students
        .where((student) => (draft.gradeOf(student) ?? 0) > 0)
        .length;
    final from = current.maxGrade.toInt();
    final to = target.maxGrade.toInt();
    final confirmed = await showConfirmDialog(
      context,
      title: target == LessonType.exam
          ? l10n.journalSwitchExamTitle
          : l10n.journalSwitchLessonTitle,
      message: gradedCount > 0
          ? l10n.journalSwitchScaleDesc(gradedCount, from, to)
          : l10n.journalSwitchScaleEmpty(from, to),
      confirmLabel: gradedCount > 0
          ? l10n.journalSwitchAndReset
          : l10n.journalSwitchConfirm,
      tone: ConfirmTone.warning,
    );
    if (!confirmed || !mounted) return;
    _notifier.setLessonType(target, original: day.type, students: day.students);
  }

  Future<void> _save() async {
    final saved = await saveJournalDraft(context, ref, _key);
    if (saved && mounted) Navigator.of(context).pop();
  }

  /// "FL-01 · Wed, 25 Nov · 14:00 — 15:30".
  String _subtitle(JournalDay day) {
    final l10n = context.l10n;
    final date = day.date;
    final weekday = day.weekday?.shortLabel(l10n);
    return [
      if (day.groupName.isNotEmpty) day.groupName,
      if (date != null) [?weekday, formatDayMonthShort(l10n, date)].join(', '),
      ?day.timeRange,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The lesson as the server has it now: "held" may change while the sheet is open.
    final day = ref.watch(journalDayProvider(_key)).valueOrNull ?? widget.day;
    final draft = ref.watch(journalDraftProvider(_key));
    final editable = isJournalEditable(ref, day);
    final role = ref.watch(currentRoleProvider);
    final canEditJournal =
        can(role, AppAction.journalEdit) && !ref.watch(isReadOnlyProvider);
    final canCancel = canCancelJournalLesson(ref, day);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    final fields = <Widget>[
      if (editable) ...[
        _TypeSegment(
          type: draft.lessonType ?? day.type,
          onChanged: (type) => _pickType(day, type),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppTextField(
          controller: _topic,
          label: l10n.journalTopic,
          hint: l10n.journalTopicHint,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(JournalLessonSheet.maxTextLength),
          ],
          onChanged: (value) {
            _notifier.setTopic(value);
            setState(() {});
          },
        ),
        if (_topic.text.trim().isEmpty) ...[
          const SizedBox(height: AppSpacing.s1h),
          Text(
            l10n.journalTopicRequired,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.appColors.warningText),
          ),
        ],
        const SizedBox(height: AppSpacing.s3),
        AppTextField(
          controller: _homework,
          label: l10n.journalHomework,
          hint: l10n.journalHomeworkHint,
          minLines: 3,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          inputFormatters: [
            LengthLimitingTextInputFormatter(JournalLessonSheet.maxTextLength),
          ],
          onChanged: _notifier.setHomework,
        ),
      ] else ...[
        _ReadOnlyText(label: l10n.journalTopic, value: day.topic),
        const SizedBox(height: AppSpacing.s3),
        _ReadOnlyText(label: l10n.journalHomework, value: day.homework),
      ],
      if (editable && can(role, AppAction.journalLessonMentor)) ...[
        const SizedBox(height: AppSpacing.s3),
        JournalMentorPicker(
          value: draft.mentorId ?? day.mentorId,
          onChanged: (id) => _notifier.setMentor(id, original: day.mentorId),
        ),
        if (draft.mentorId != null) ...[
          const SizedBox(height: AppSpacing.s1h),
          Text(
            l10n.journalMentorChangedHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ] else if (day.mentorName != null) ...[
        const SizedBox(height: AppSpacing.s3),
        AppLabeledField(
          label: l10n.journalLessonMentorLabel,
          child: AppTile(
            title: day.mentorName!,
            leading: InitialsAvatar(
              name: day.mentorName!,
              id: day.mentorId ?? 0,
            ),
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.s4),
      JournalLessonStatusBlock(groupId: widget.groupId, day: day),
      if (canEditJournal || canCancel) ...[
        const SizedBox(height: AppSpacing.s4),
        _LessonActions(
          add: !canEditJournal
              ? null
              : AppButton(
                  label: l10n.journalAddLessonButton,
                  icon: Icons.add_rounded,
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.medium,
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(JournalLessonSheetResult.addLesson),
                ),
          cancel: !canCancel
              ? null
              : AppButton(
                  label: l10n.journalCancelLessonButton,
                  icon: Icons.delete_outline_rounded,
                  variant: AppButtonVariant.dangerOutline,
                  size: AppButtonSize.medium,
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(JournalLessonSheetResult.cancelLesson),
                ),
        ),
      ],
    ];

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              child: AppSheetHeader(
                title: l10n.journalLessonSheetTitle,
                subtitle: _subtitle(day),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: fields,
                ),
              ),
            ),
            if (editable)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  0,
                  AppSpacing.s4,
                  AppSpacing.s4,
                ),
                child: AppButton(
                  label: l10n.journalEntrySave,
                  icon: Icons.check_rounded,
                  loading: draft.saving,
                  onPressed: draft.isDirty && !draft.saving ? _save : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "+ Extra lesson" and "Cancel the lesson", one under the other: two long phrases do not fit side
/// by side on a phone without being cut.
class _LessonActions extends StatelessWidget {
  const _LessonActions({required this.add, required this.cancel});

  final Widget? add;
  final Widget? cancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?add,
        if (add != null && cancel != null)
          const SizedBox(height: AppSpacing.s2),
        ?cancel,
      ],
    );
  }
}

/// "Lesson type": Regular · 0–10 / Exam · 0–100. A test or a practice counts as regular here: only
/// the scale of the grades is chosen.
class _TypeSegment extends StatelessWidget {
  const _TypeSegment({required this.type, required this.onChanged});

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

/// A caption over a value, for a person who cannot edit. An empty value reads "Not specified".
class _ReadOnlyText extends StatelessWidget {
  const _ReadOnlyText({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          text ?? context.l10n.notSpecified,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: text == null ? scheme.onSurfaceVariant : null,
          ),
        ),
      ],
    );
  }
}
