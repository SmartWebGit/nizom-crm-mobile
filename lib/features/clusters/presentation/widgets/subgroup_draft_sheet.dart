import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_field.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_classroom_select.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_mentor_select.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_time_row.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// A new subgroup: the subject (of the cluster's menu, not yet taken), the mentor, the classroom,
/// the lesson time and the dates.
///
/// In the form of a new cluster group it only returns the filled [SubgroupDraft]; on a cluster
/// group that exists ([cohortId]) it adds the subgroup at once, asking first when the mentor is
/// busy elsewhere at that time.
class SubgroupDraftSheet extends ConsumerStatefulWidget {
  const SubgroupDraftSheet({
    super.key,
    required this.subjects,
    this.draft,
    this.cohortId,
    this.termStart,
    this.termEnd,
  });

  /// The subjects that may be picked.
  final List<ClusterSubject> subjects;

  /// What was filled before (a row of the new group's form).
  final SubgroupDraft? draft;
  final int? cohortId;

  /// The cluster group's term, as far as it is known: the lessons have to be inside it.
  final DateTime? termStart;
  final DateTime? termEnd;

  static Future<SubgroupDraft?> show(
    BuildContext context, {
    required List<ClusterSubject> subjects,
    SubgroupDraft? draft,
    int? cohortId,
    DateTime? termStart,
    DateTime? termEnd,
  }) => showAppSheet<SubgroupDraft>(
    context,
    guarded: true,
    builder: (_) => SubgroupDraftSheet(
      subjects: subjects,
      draft: draft,
      cohortId: cohortId,
      termStart: termStart,
      termEnd: termEnd,
    ),
  );

  @override
  ConsumerState<SubgroupDraftSheet> createState() => _SubgroupDraftSheetState();
}

class _SubgroupDraftSheetState extends ConsumerState<SubgroupDraftSheet> {
  late int? _subjectId =
      widget.draft?.subjectId ??
      (widget.subjects.length == 1 ? widget.subjects.single.subjectId : null);
  late int? _mentorId = widget.draft?.mentorId;
  late int? _classroomId = widget.draft?.classroomId;
  late TimeOfDay? _start = widget.draft?.start;
  late TimeOfDay? _end = widget.draft?.end;
  late Set<DateTime> _dates = {...?widget.draft?.dates};
  bool _tried = false;
  bool _busy = false;
  Object? _error;

  void _edit(VoidCallback change) => setState(() {
    change();
    _error = null;
  });

  bool get _mentorWithoutContract {
    final mentors = ref.read(activeMentorOptionsProvider).value;
    return mentors != null &&
        mentors.any((m) => m.id == _mentorId && !m.hasActiveContract);
  }

  SubgroupDraft? _read() {
    final subjectId = _subjectId;
    if (subjectId == null || _mentorWithoutContract) return null;
    final draft = SubgroupDraft(
      subjectId: subjectId,
      subjectName: widget.subjects
          .firstWhere(
            (subject) => subject.subjectId == subjectId,
            orElse: () => ClusterSubject(subjectId: subjectId, subjectName: ''),
          )
          .subjectName,
      mentorId: _mentorId,
      classroomId: _classroomId,
      start: _start,
      end: _end,
      dates: _dates,
    );
    return draft.isComplete ? draft : null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _tried = true);
    final draft = _read();
    if (draft == null) return invalidFormFeedback();
    final navigator = Navigator.of(context);
    final cohortId = widget.cohortId;
    if (cohortId == null) {
      navigator.pop(draft);
      return;
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(cohortActionsProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await sendWithMentorConflictCheck<bool>(context, ({
        required bool confirmMentorConflict,
      }) async {
        await actions.addSubgroup(
          cohortId,
          draft,
          confirmMentorConflict: confirmMentorConflict,
        );
        return true;
      });
      if (saved != true) return;
      messenger.showSuccess(l10n.clustersSubgroupAdded);
      if (mounted) navigator.pop(draft);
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
    final isReadOnly = widget.cohortId != null && ref.watch(isReadOnlyProvider);
    final enabled = !_busy && !isReadOnly;
    final error = _error;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => [
        _subjectId,
        _mentorId,
        _classroomId,
        _start,
        _end,
        ...(_dates.toList()..sort()),
      ],
      isBusy: _busy,
      child: AppSheetFrame(
        title: l10n.clustersSubgroupAdd,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.subjects.isEmpty) ...[
              AppErrorPlate(message: l10n.clustersSubgroupNoFreeSubjects),
              gap,
            ],
            AppSelect<int>(
              label: l10n.clustersSubjectPick,
              labelAbove: true,
              hint: l10n.groupFormPick,
              enabled: enabled,
              options: [
                for (final subject in widget.subjects)
                  AppSelectOption(
                    value: subject.subjectId,
                    label: subject.subjectName,
                  ),
              ],
              value: _subjectId,
              errorText: _tried && _subjectId == null
                  ? l10n.clustersSubgroupSubjectMissing
                  : null,
              onChanged: (id) => _edit(() => _subjectId = id),
            ),
            gap,
            GroupMentorSelect(
              value: _mentorId,
              enabled: enabled,
              missing: _tried,
              onChanged: (id) => _edit(() => _mentorId = id),
            ),
            gap,
            GroupClassroomSelect(
              value: _classroomId,
              enabled: enabled,
              onChanged: (id) => _edit(() => _classroomId = id),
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
            LessonDatesField(
              value: LessonDatesPick(dates: _dates),
              termStart: widget.termStart,
              termEnd: widget.termEnd,
              missing: _tried,
              enabled: enabled,
              onChanged: (pick) => _edit(() => _dates = pick.dates),
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.clustersSubgroupAddError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: widget.cohortId == null
                  ? l10n.done
                  : l10n.clustersSubgroupAdd,
              loading: _busy,
              locked: isReadOnly,
              onPressed: _busy || widget.subjects.isEmpty ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
