import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_create.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_texts.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_mentor_picker.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The form of an extra lesson: a lesson on a date outside the schedule, opened from the day screen
/// as a bottom sheet. Only from today on, unless the person may edit the past (Manager and
/// SuperAdmin), who then give a reason. A teacher who teaches another group at that time is asked
/// first.
class JournalAddLessonSheet extends ConsumerStatefulWidget {
  const JournalAddLessonSheet({super.key, required this.groupId});

  final int groupId;

  static Future<void> show(BuildContext context, {required int groupId}) {
    return showAppSheet<void>(
      context,
      guarded: true,
      builder: (_) => JournalAddLessonSheet(groupId: groupId),
    );
  }

  @override
  ConsumerState<JournalAddLessonSheet> createState() =>
      _JournalAddLessonSheetState();
}

class _JournalAddLessonSheetState extends ConsumerState<JournalAddLessonSheet> {
  final _form = GlobalKey<FormState>();
  final _topic = TextEditingController();
  final _reason = TextEditingController();

  DateTime _date = parseDate(dushanbeToday()) ?? dushanbeNow();
  TimeOfDay? _start;
  TimeOfDay? _end;
  LessonType _type = LessonType.regular;
  int? _mentorId;
  bool _busy = false;

  @override
  void dispose() {
    _topic.dispose();
    _reason.dispose();
    super.dispose();
  }

  bool get _isPast => isBeforeDushanbeToday(_date);

  /// The end must come after the start; both may be left empty.
  bool get _endBeforeStart {
    final start = _start;
    final end = _end;
    if (start == null || end == null) return false;
    return end.hour * 60 + end.minute <= start.hour * 60 + start.minute;
  }

  Future<void> _submit() async {
    if (_busy) return;
    // The end picker shows its error already, `validateForm` shakes it together with the fields.
    if (!validateForm(_form) || _endBeforeStart) return;

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final reason = _isPast ? _reason.text.trim() : null;

    setState(() => _busy = true);
    try {
      final created = await sendWithMentorConflictCheck<bool>(
        context,
        ({required bool confirmMentorConflict}) => ref
            .read(journalActionsProvider)
            .createLesson(
              widget.groupId,
              JournalLessonCreate(
                date: _date,
                startTime: _start,
                endTime: _end,
                topic: _topic.text,
                lessonType: _type,
                mentorId: _mentorId,
                reason: reason,
                confirmMentorConflict: confirmMentorConflict,
              ),
            ),
      );
      // Not confirmed: the form stays open with what was typed.
      if (created != true) return;

      await _openNewLesson();
      messenger.showSuccess(l10n.journalLessonAdded);
      if (mounted) navigator.pop();
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Opens the new lesson: its month (or lesson block), then the lesson on that date. The lesson is
  /// already saved, so a failed list load only leaves the default lesson on screen.
  Future<void> _openNewLesson() async {
    final groupId = widget.groupId;
    final nav = ref.read(journalNavProvider(groupId).notifier);
    try {
      final blocks = await ref.read(journalBlocksProvider(groupId).future);
      final period = periodOfDate(blocks, _date);
      nav.selectPeriod(period);
      final lessons = await ref.read(
        journalLessonsProvider((groupId: groupId, period: period)).future,
      );
      final lesson = lessonOnDate(lessons, _date);
      if (lesson != null) nav.selectLesson(lesson.id);
    } on Object {
      // Shown by the strip after its next load.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final canPast = can(role, AppAction.scheduleEditPast);
    final canChangeMentor = can(role, AppAction.journalLessonMentor);

    return UnsavedSheetGuard(
      values: () => [
        _date,
        _start,
        _end,
        _topic.text,
        _type,
        _mentorId,
        _reason.text,
      ],
      isBusy: _busy,
      child: AppSheetFrame(
        title: l10n.journalAddLessonTitle,
        subtitle: l10n.journalAddLessonHint,
        footer: AppButton(
          label: l10n.journalAddLessonSubmit,
          icon: LucideIcons.plus,
          loading: _busy,
          onPressed: _busy ? null : _submit,
        ),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppDatePickerField(
                label: l10n.journalLessonDate,
                value: _date,
                minDate: canPast ? null : parseDate(dushanbeToday()),
                onChanged: (date) => setState(() => _date = date),
              ),
              const SizedBox(height: AppSpacing.s3),
              Row(
                children: [
                  Expanded(
                    child: AppTimePickerField(
                      label: l10n.journalLessonStart,
                      hint: '--:--',
                      value: _start,
                      onChanged: (time) => setState(() => _start = time),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: AppTimePickerField(
                      label: l10n.journalLessonEnd,
                      hint: '--:--',
                      value: _end,
                      errorText: _endBeforeStart
                          ? l10n.journalEndBeforeStart
                          : null,
                      onChanged: (time) => setState(() => _end = time),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              AppTextField(
                controller: _topic,
                label: l10n.journalTopic,
                hint: l10n.journalTopicHint,
                maxLines: 2,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    JournalLessonTexts.maxTextLength,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              AppChoiceChips<LessonType>(
                label: l10n.journalLessonTypeField,
                value: _type,
                options: [
                  for (final type in LessonType.values)
                    AppSelectOption<LessonType>(
                      value: type,
                      label: type.label(l10n),
                    ),
                ],
                onChanged: (type) => setState(() => _type = type),
              ),
              if (canChangeMentor) ...[
                const SizedBox(height: AppSpacing.s3),
                JournalMentorPicker(
                  value: _mentorId,
                  onChanged: (id) => setState(() => _mentorId = id),
                ),
              ],
              if (_isPast) ...[
                const SizedBox(height: AppSpacing.s3),
                PastEditReasonField(controller: _reason),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
