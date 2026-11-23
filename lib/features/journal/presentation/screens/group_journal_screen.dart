import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_strip.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_title.dart';

/// The journal of one group, day view: pick a month and a lesson, mark attendance, put grades,
/// write the topic and the homework, save once. Opened above the tab bar (root navigator).
///
/// The student sees it too, read-only: what may be changed is decided by the lesson itself
/// (`canEdit`), the role and the center's subscription (see `isJournalEditable`).
class GroupJournalScreen extends ConsumerWidget {
  const GroupJournalScreen({super.key, required this.groupId});

  final int groupId;

  /// Pull to refresh: months, the lessons of the month and the lesson on screen. Unsaved changes
  /// are not touched, they live in the draft.
  Future<void> _refresh(WidgetRef ref) async {
    final lesson = ref.read(journalActiveLessonProvider(groupId)).valueOrNull;
    ref.invalidate(journalMonthsProvider(groupId));
    ref.invalidate(journalLessonsProvider);
    if (lesson == null) return;
    try {
      final _ = await ref.refresh(
        journalDayProvider((groupId: groupId, lessonId: lesson.id)).future,
      );
    } on Object {
      // The day shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;
    final hasUnsaved =
        lesson != null &&
        ref.watch(
          journalDraftProvider(
            (groupId: groupId, lessonId: lesson.id),
          ).select((draft) => draft.isDirty),
        );

    return PopScope(
      // Back with unsaved changes asks first; the dialog's "Leave" pops by hand.
      canPop: !hasUnsaved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmDiscardJournalChanges(context, ref, groupId);
        if (leave && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: JournalTitle(groupId: groupId)),
        body: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s2,
              AppSpacing.screenH,
              AppSpacing.s5,
            ),
            children: [
              JournalMonthBar(groupId: groupId),
              JournalLessonStrip(groupId: groupId),
              const SizedBox(height: AppSpacing.s3),
              JournalDayBody(groupId: groupId),
            ],
          ),
        ),
        bottomNavigationBar: JournalSaveBar(groupId: groupId),
      ),
    );
  }
}
