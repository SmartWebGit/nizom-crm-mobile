import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_snack_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// Marks several past lessons of the month as held in one go: a checkbox per lesson. Every
/// lesson that can be marked starts checked (the usual case is "everything that has taken place");
/// the person unticks the ones that did not happen.
class JournalHeldSheet extends ConsumerStatefulWidget {
  const JournalHeldSheet({
    super.key,
    required this.groupId,
    required this.month,
  });

  final int groupId;
  final JournalMonth month;

  /// Lessons the person may mark now: the server allows it for this lesson, its day has come,
  /// and it is not marked yet.
  static List<JournalLesson> candidatesOf(List<JournalLesson> lessons) => [
    for (final lesson in lessons)
      if (lesson.canSetHeld &&
          lesson.date != null &&
          !lesson.isInFuture &&
          lesson.status != LessonStatus.held)
        lesson,
  ];

  static Future<void> show(
    BuildContext context, {
    required int groupId,
    required JournalMonth month,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) => JournalHeldSheet(groupId: groupId, month: month),
    );
  }

  @override
  ConsumerState<JournalHeldSheet> createState() => _JournalHeldSheetState();
}

class _JournalHeldSheetState extends ConsumerState<JournalHeldSheet> {
  /// `null` until the person touches a checkbox; then the set of ids that stay checked.
  Set<int>? _picked;
  bool _busy = false;

  JournalMonthKey get _key => (groupId: widget.groupId, month: widget.month);

  /// The checked ids among the candidates. A lesson that left the list is dropped from the set.
  Set<int> _checkedIn(List<JournalLesson> candidates) {
    final all = {for (final lesson in candidates) lesson.id};
    final picked = _picked;
    return picked == null ? all : picked.intersection(all);
  }

  void _toggle(int id, Set<int> checked) {
    final next = {...checked};
    if (!next.remove(id)) next.add(id);
    setState(() => _picked = next);
  }

  Future<void> _submit(Set<int> ids) async {
    if (_busy || ids.isEmpty) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _busy = true);
    try {
      await ref.read(journalActionsProvider).markHeldBulk(ids.toList());
      messenger.showSuccess(l10n.journalHeldBulkDone(ids.length));
      navigator.pop();
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lessons = ref.watch(journalLessonsProvider(_key));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: l10n.journalUnmarkedTitle,
            subtitle: l10n.journalUnmarkedNote,
          ),
          const SizedBox(height: AppSpacing.s3),
          lessons.when(
            loading: () => const _LessonsSkeleton(),
            error: (error, _) => ErrorState(
              message: errorMessage(l10n, error),
              onRetry: () => ref.invalidate(journalLessonsProvider(_key)),
            ),
            data: (all) => _dataBody(context, all),
          ),
        ],
      ),
    );
  }

  Widget _dataBody(BuildContext context, List<JournalLesson> all) {
    final l10n = context.l10n;
    final candidates = JournalHeldSheet.candidatesOf(all);
    if (candidates.isEmpty) {
      return EmptyState(
        message: l10n.journalMarkHeldEmpty,
        icon: Icons.event_available_outlined,
        // Already on the white sheet.
        framed: false,
      );
    }

    final checked = _checkedIn(candidates);
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxListHeight),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: candidates.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s1h),
            itemBuilder: (context, index) {
              final lesson = candidates[index];
              return _LessonCheck(
                lesson: lesson,
                checked: checked.contains(lesson.id),
                onTap: _busy ? null : () => _toggle(lesson.id, checked),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        AppButton(
          label: l10n.journalMarkHeldSubmit(checked.length),
          icon: Icons.check,
          variant: AppButtonVariant.success,
          loading: _busy,
          onPressed: checked.isEmpty || _busy ? null : () => _submit(checked),
        ),
      ],
    );
  }
}

/// "[x] Mon, 16 Nov": one lesson to mark, as a row of the kit. An exam or a test says so.
class _LessonCheck extends StatelessWidget {
  const _LessonCheck({
    required this.lesson,
    required this.checked,
    required this.onTap,
  });

  final JournalLesson lesson;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final date = lesson.date;
    final weekday = lesson.weekday?.shortLabel(l10n);

    return Semantics(
      checked: checked,
      child: AppTile(
        title: [
          ?weekday,
          if (date != null) formatDayMonthShort(l10n, date),
        ].join(', '),
        subtitle: lesson.type == LessonType.regular
            ? null
            : lesson.type.label(l10n),
        leading: Icon(
          checked
              ? Icons.check_box_rounded
              : Icons.check_box_outline_blank_rounded,
          color: checked
              ? colors.primaryFill
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        trailing: const SizedBox.shrink(),
        onTap: onTap,
      ),
    );
  }
}

/// Three grey rows while the month's lessons load.
class _LessonsSkeleton extends StatelessWidget {
  const _LessonsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBox(height: AppSpacing.s5),
        SizedBox(height: AppSpacing.s3),
        SkeletonBox(height: AppSpacing.s5),
        SizedBox(height: AppSpacing.s3),
        SkeletonBox(height: AppSpacing.s5),
      ],
    );
  }
}
