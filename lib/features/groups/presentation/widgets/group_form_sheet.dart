import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_classroom_select.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_course_select.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_days_field.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_form_error.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_mentor_select.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_time_row.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// `code` of "this teacher has no payroll contract in force" (`nizom-docs/api/groups.md`).

/// "New group" and "Edit group" for the branch's admin and manager: the name, the course, the
/// mentor, the lesson days and time, the classroom and a description. A busy mentor or classroom
/// is asked about and can be saved anyway. The picture and the group's start stay on the web.
class GroupFormSheet extends ConsumerStatefulWidget {
  const GroupFormSheet({super.key, this.group});

  /// The course group to edit; `null` for a new one.
  final Group? group;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const GroupFormSheet(),
  );

  static Future<void> edit(BuildContext context, Group group) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => GroupFormSheet(group: group),
      );

  @override
  ConsumerState<GroupFormSheet> createState() => _GroupFormSheetState();
}

class _GroupFormSheetState extends ConsumerState<GroupFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.group?.name);
  late final _description = TextEditingController(
    text: widget.group?.description,
  );
  late int? _courseId = widget.group?.courseId;
  late int? _mentorId = _positive(widget.group?.mentor.id);
  late int? _classroomId = widget.group?.classroom?.id;
  late Set<Weekday> _days = widget.group?.lessonDays ?? const {};
  late TimeOfDay? _start = parseTime(widget.group?.lessonStartTime);
  late TimeOfDay? _end = parseTime(widget.group?.lessonEndTime);

  /// The person pressed the button once: empty pickers now say what is missing.
  bool _tried = false;
  bool _busy = false;
  Object? _error;

  static int? _positive(int? id) => id == null || id <= 0 ? null : id;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Changes a field and takes the last refusal off the screen.
  void _edit(VoidCallback change) => setState(() {
    change();
    _error = null;
  });

  /// A newly picked mentor without a contract. The group's own mentor is not checked again: the
  /// server looks at the contract of a new mentor only, so a lapsed one does not block a rename.
  bool get _mentorWithoutContract {
    if (_mentorId == widget.group?.mentor.id) return false;
    final mentors = ref.read(activeMentorOptionsProvider).value;
    return mentors != null &&
        mentors.any((m) => m.id == _mentorId && !m.hasActiveContract);
  }

  /// The form as the server takes it, or `null` while something is missing or wrong.
  GroupForm? _readForm() {
    final valid = validateForm(_formKey);
    final courseId = _courseId;
    final mentorId = _mentorId;
    final start = _start;
    final end = _end;
    if (!valid ||
        courseId == null ||
        mentorId == null ||
        _mentorWithoutContract ||
        _days.isEmpty ||
        start == null ||
        end == null ||
        !GroupFormRules.endsAfterStart(start, end)) {
      return null;
    }
    return GroupForm(
      name: _name.text.trim(),
      description: _description.text.trim(),
      courseId: courseId,
      mentorId: mentorId,
      classroomId: _classroomId,
      lessonDays: _days,
      lessonStart: start,
      lessonEnd: end,
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _tried = true);
    final form = _readForm();
    if (form == null) return invalidFormFeedback();

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final group = widget.group;
    final actions = ref.read(groupActionsProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await sendWithMentorConflictCheck<bool>(context, ({
        required bool confirmMentorConflict,
      }) async {
        if (group == null) {
          await actions.create(form, confirmConflicts: confirmMentorConflict);
        } else {
          await actions.update(
            group.id,
            form,
            confirmConflicts: confirmMentorConflict,
          );
        }
        return true;
      });
      // Not confirmed: the form stays open with what was typed.
      if (saved != true) return;
      messenger.showSuccess(
        group == null ? l10n.groupCreated : l10n.groupSaved,
      );
      navigator.pop(true);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error);
        refusedFormFeedback();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = widget.group;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !_busy && !isReadOnly;
    final error = _error;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: _busy,
      values: () => [
        _name.text,
        _description.text,
        _courseId,
        _mentorId,
        _classroomId,
        (_days.map((value) => value.index).toList()..sort()).join(),
        _start,
        _end,
      ],
      child: AppSheetFrame(
        title: group == null ? l10n.groupCreateTitle : l10n.groupEditTitle,
        subtitle: group == null
            ? l10n.groupCreateSubtitle
            : l10n.groupEditSubtitle,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: l10n.groupFormName,
                hint: l10n.groupFormNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(GroupFormRules.nameMax),
                ],
                onChanged: (_) => _edit(() {}),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.groupFormNameMissing
                    : null,
              ),
              gap,
              GroupCourseSelect(
                value: _courseId,
                current: group,
                missing: _tried,
                enabled: enabled,
                onChanged: (id) => _edit(() => _courseId = id),
              ),
              gap,
              GroupMentorSelect(
                value: _mentorId,
                current: group?.mentor,
                missing: _tried,
                enabled: enabled,
                onChanged: (id) => _edit(() => _mentorId = id),
              ),
              gap,
              GroupDaysField(
                value: _days,
                enabled: enabled,
                errorText: _tried && _days.isEmpty
                    ? l10n.groupFormDaysMissing
                    : null,
                onChanged: (days) => _edit(() => _days = days),
              ),
              gap,
              GroupTimeRow(
                start: _start,
                end: _end,
                missing: _tried,
                enabled: enabled,
                onStart: (time) => _edit(() => _start = time),
                onEnd: (time) => _edit(() => _end = time),
              ),
              gap,
              GroupClassroomSelect(
                value: _classroomId,
                current: group?.classroom,
                enabled: enabled,
                onChanged: (id) => _edit(() => _classroomId = id),
              ),
              gap,
              AppTextField(
                controller: _description,
                label: l10n.groupFormDescription,
                hint: l10n.fieldOptional,
                enabled: enabled,
                maxLines: 2,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    GroupFormRules.descriptionMax,
                  ),
                ],
                onChanged: (_) => _edit(() {}),
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: groupFormError(l10n, error, isNew: group == null),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: group == null
                    ? l10n.groupCreateSubmit
                    : l10n.groupEditSubmit,
                loading: _busy,
                locked: isReadOnly,
                onPressed: _busy ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
