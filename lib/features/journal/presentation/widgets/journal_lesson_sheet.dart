import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_actions.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_mentor.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_status_block.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_texts.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_type_segment.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_read_only_text.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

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

    final gradedCount = draft.gradedCount(day.students);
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
      tone: AppTone.warning,
    );
    if (!confirmed || !mounted) return;
    // A save may have been answered while the question was open.
    final now = ref.read(journalDayProvider(_key)).value ?? day;
    _notifier.setLessonType(target, original: now.type, students: now.students);
  }

  Future<void> _save() async {
    final saved = await saveJournalDraft(context, ref, _key);
    if (saved && mounted) Navigator.of(context).pop();
  }

  /// "FL-01 · Wed, 25 Nov · 14:00 — 15:30".
  String _subtitle(JournalDay day) {
    return [
      if (day.groupName.isNotEmpty) day.groupName,
      ?formatLessonDay(context.l10n, day.date, day.weekday),
      ?day.timeRange,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The lesson as the server has it now: "held" may change while the sheet is open.
    final day = ref.watch(journalDayProvider(_key)).value ?? widget.day;
    final draft = ref.watch(journalDraftProvider(_key));
    final editable = isJournalEditable(ref, day);
    final role = ref.watch(currentRoleProvider);
    final canEditJournal =
        can(role, AppAction.journalEdit) && !ref.watch(isReadOnlyProvider);
    final canCancel = canCancelJournalLesson(ref, day);

    final canPickMentor = editable && can(role, AppAction.journalLessonMentor);

    final fields = <Widget>[
      if (editable) ...[
        JournalLessonTypeSegment(
          type: draft.lessonType ?? day.type,
          onChanged: (type) => _pickType(day, type),
        ),
        const SizedBox(height: AppSpacing.s4),
        JournalLessonTexts(
          topic: _topic,
          homework: _homework,
          onTopicChanged: (value) {
            _notifier.setTopic(value);
            setState(() {});
          },
          onHomeworkChanged: _notifier.setHomework,
        ),
      ] else ...[
        JournalReadOnlyText(label: l10n.journalTopic, value: day.topic),
        const SizedBox(height: AppSpacing.s3),
        JournalReadOnlyText(label: l10n.journalHomework, value: day.homework),
      ],
      if (canPickMentor || day.mentorName != null) ...[
        const SizedBox(height: AppSpacing.s3),
        JournalLessonMentor(
          canPick: canPickMentor,
          mentorId: canPickMentor
              ? draft.mentorId ?? day.mentorId
              : day.mentorId,
          mentorName: day.mentorName,
          changed: (draft.mentorId ?? day.mentorId) != day.mentorId,
          onChanged: (id) => _notifier.setMentor(id, original: day.mentorId),
        ),
      ],
      // "Not held" is the staff's bookkeeping (it pays the mentor): a student does not see it.
      if (!isJournalViewer(ref)) ...[
        const SizedBox(height: AppSpacing.s4),
        JournalLessonStatusBlock(groupId: widget.groupId, day: day),
      ],
      if (canEditJournal || canCancel) ...[
        const SizedBox(height: AppSpacing.s4),
        JournalLessonActions(
          onAddLesson: canEditJournal
              ? () =>
                    Navigator.of(context)
                        .pop(JournalLessonSheetResult.addLesson)
              : null,
          onCancelLesson: canCancel
              ? () =>
                    Navigator.of(context)
                        .pop(JournalLessonSheetResult.cancelLesson)
              : null,
        ),
      ],
    ];

    return AppSheetFrame(
      title: l10n.journalLessonSheetTitle,
      subtitle: _subtitle(day),
      footer: editable
          ? AppButton(
              label: l10n.journalEntrySave,
              icon: LucideIcons.check,
              loading: draft.saving,
              onPressed: draft.isDirty && !draft.saving ? _save : null,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: fields,
      ),
    );
  }
}
