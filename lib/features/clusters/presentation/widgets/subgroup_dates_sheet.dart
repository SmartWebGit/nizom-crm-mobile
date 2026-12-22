import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_schedule.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_field.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_time_row.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Lesson dates" of a subgroup: the time and the days from tomorrow on, prefilled with the current
/// ones. Past lessons stay in the journal as they are. A mentor busy elsewhere is asked about.
class SubgroupDatesSheet extends ConsumerStatefulWidget {
  const SubgroupDatesSheet({
    super.key,
    required this.cohortId,
    required this.subgroup,
  });

  final int cohortId;
  final ClusterSubgroup subgroup;

  static Future<void> show(
    BuildContext context, {
    required int cohortId,
    required ClusterSubgroup subgroup,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => SubgroupDatesSheet(cohortId: cohortId, subgroup: subgroup),
  );

  @override
  ConsumerState<SubgroupDatesSheet> createState() => _SubgroupDatesSheetState();
}

class _SubgroupDatesSheetState extends ConsumerState<SubgroupDatesSheet> {
  /// `null` until the current schedule is loaded.
  Set<DateTime>? _dates;
  TimeOfDay? _start;
  TimeOfDay? _end;
  bool _tried = false;
  bool _busy = false;
  Object? _error;

  void _seed(SubgroupSchedule schedule) {
    if (_dates != null) return;
    final today = parseDate(dushanbeToday())!;
    _dates = {
      for (final day in schedule.lessonDates)
        if (day.isAfter(today)) day,
    };
    _start = parseTime(
      schedule.lessonStartTime ?? widget.subgroup.lessonStartTime,
    );
    _end = parseTime(schedule.lessonEndTime ?? widget.subgroup.lessonEndTime);
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    _error = null;
  });

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _tried = true);
    final dates = _dates;
    final start = _start;
    final end = _end;
    if (dates == null ||
        dates.isEmpty ||
        start == null ||
        end == null ||
        end.hour * 60 + end.minute <= start.hour * 60 + start.minute) {
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final actions = ref.read(cohortActionsProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await sendWithMentorConflictCheck<bool>(context, ({
        required bool confirmMentorConflict,
      }) async {
        await actions.setLessonDates(
          widget.cohortId,
          widget.subgroup.groupId,
          dates: dates,
          start: start,
          end: end,
          confirmMentorConflict: confirmMentorConflict,
        );
        return true;
      });
      if (saved != true) return;
      messenger.showSuccess(l10n.clustersDatesSaved);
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
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !_busy && !isReadOnly;
    final ids = (widget.cohortId, widget.subgroup.groupId);
    final error = _error;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: l10n.clustersSubgroupDates,
      subtitle: widget.subgroup.subject,
      child: AsyncBlock<SubgroupSchedule>(
        value: ref.watch(subgroupScheduleProvider(ids)),
        onRetry: () => ref.invalidate(subgroupScheduleProvider(ids)),
        loading: const SkeletonBox(height: 160),
        data: (schedule) {
          _seed(schedule);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.clustersDatesHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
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
                value: _dates ?? const {},
                missing: _tried,
                enabled: enabled,
                onChanged: (dates) => _edit(() => _dates = dates),
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.clustersDatesError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.studentSaveSubmit,
                loading: _busy,
                locked: isReadOnly,
                onPressed: _busy ? null : _submit,
              ),
            ],
          );
        },
      ),
    );
  }
}
