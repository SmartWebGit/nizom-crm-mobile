import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/past_edit.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_result.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_dates_fields.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_week_fields.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_time_row.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The filled part of `SubgroupScheduleSheet`: how the lessons go (days of the week or dates), the
/// time and the fields of the chosen way. A mentor busy elsewhere is asked about; moving the term
/// into the past needs a reason, and only a manager may (`nizom-docs/api/clusters.md` §13.4).
class SubgroupScheduleForm extends ConsumerStatefulWidget {
  const SubgroupScheduleForm({
    super.key,
    required this.subgroupId,
    required this.schedule,
    required this.cohort,
    required this.onDatesSaved,
  });

  final int subgroupId;
  final SubgroupSchedule schedule;

  /// Its term bounds the subgroup's one.
  final ClusterGroup cohort;
  final ValueChanged<LessonDatesResult> onDatesSaved;

  @override
  ConsumerState<SubgroupScheduleForm> createState() =>
      _SubgroupScheduleFormState();
}

class _SubgroupScheduleFormState extends ConsumerState<SubgroupScheduleForm>
    with SheetSubmit<SubgroupScheduleForm> {
  late SubgroupScheduleDraft _draft = SubgroupScheduleDraft.of(
    widget.schedule,
    cohortStart: widget.cohort.startDate,
    cohortEnd: widget.cohort.endDate,
  );
  final _reason = TextEditingController();
  bool _tried = false;

  /// The server saw a change of the past that the form did not.
  bool _reasonAsked = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _edit(SubgroupScheduleDraft draft) {
    _draft = draft;
    clearSubmitError();
  }

  bool get _needsReason =>
      !_draft.byDates && (_draft.changesPast || _reasonAsked);

  PastEditRules get _pastRules => PastEditRules(
    canEditPast: can(ref.read(currentRoleProvider), AppAction.scheduleEditPast),
    forceReason: _reasonAsked,
  );

  Future<void> _submit() async {
    setState(() => _tried = true);
    final draft = _draft;
    final pastError = _pastRules.validate(
      isPast: draft.changesPast,
      reason: _reason.text,
    );
    if (!draft.isComplete || (_needsReason && pastError != null)) {
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitUnlessDeclined(() async {
      final saved = await sendWithMentorConflictCheck<bool>(
        context,
        ({required bool confirmMentorConflict}) =>
            _send(draft, confirmMentorConflict: confirmMentorConflict),
      );
      if (saved != true) return false;
      messenger.showSuccess(l10n.clustersScheduleSaved);
      return true;
    });
  }

  Future<bool> _send(
    SubgroupScheduleDraft draft, {
    required bool confirmMentorConflict,
  }) async {
    final actions = ref.read(cohortActionsProvider);
    if (draft.byDates) {
      final result = await actions.setLessonDates(
        widget.cohort.id,
        widget.subgroupId,
        draft.datesPlan,
        confirmMentorConflict: confirmMentorConflict,
      );
      widget.onDatesSaved(result);
      return true;
    }
    try {
      await actions.reschedule(
        widget.cohort.id,
        widget.subgroupId,
        draft.weekPlan(reason: _needsReason ? _reason.text.trim() : null),
        confirmMentorConflict: confirmMentorConflict,
      );
      return true;
    } on ApiException catch (error) {
      if (error.code == CohortsRepository.reasonRequiredCode && mounted) {
        setState(() => _reasonAsked = true);
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final draft = _draft;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [..._draft.values, _reason.text],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmented<bool>(
            segments: [
              AppSegment(value: false, label: l10n.clustersScheduleByWeekdays),
              AppSegment(value: true, label: l10n.clusterByDates),
            ],
            selected: draft.byDates,
            onChanged: (byDates) {
              if (enabled) _edit(draft.copyWith(byDates: byDates));
            },
          ),
          gap,
          if (draft.switchesMode)
            AppNotice(
              icon: LucideIcons.repeat,
              message: draft.byDates
                  ? l10n.clustersScheduleToDates
                  : l10n.clustersScheduleToWeekdays,
            )
          else
            Text(
              l10n.clustersDatesHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          gap,
          GroupTimeRow(
            start: draft.start,
            end: draft.end,
            missing: _tried,
            enabled: enabled,
            onStart: (time) => _edit(draft.copyWith(start: time)),
            onEnd: (time) => _edit(draft.copyWith(end: time)),
          ),
          gap,
          if (draft.byDates)
            SubgroupDatesFields(
              draft: draft,
              cohort: widget.cohort,
              missing: _tried,
              enabled: enabled,
              onChanged: _edit,
            )
          else ...[
            SubgroupWeekFields(
              draft: draft,
              cohort: widget.cohort,
              pastRules: _pastRules,
              missing: _tried,
              enabled: enabled,
              onChanged: _edit,
            ),
            if (_needsReason && _pastRules.canEditPast) ...[
              gap,
              PastEditReasonField(
                controller: _reason,
                enabled: enabled,
                autovalidateMode: _tried
                    ? AutovalidateMode.always
                    : AutovalidateMode.disabled,
                onChanged: (_) => clearSubmitError(),
              ),
            ],
          ],
          if (error != null) ...[
            gap,
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: l10n.clustersScheduleError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.studentSaveSubmit,
            loading: submitting,
            locked: isReadOnly,
            onPressed: submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
