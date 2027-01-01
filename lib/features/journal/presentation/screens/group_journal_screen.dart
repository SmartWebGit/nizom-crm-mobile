import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_nav.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_discard_guard.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_more_button.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_title.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_unmarked_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/leave_guard_scope.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_banner.dart';

/// The journal of one group. Two views, switched at the top:
///  - the day: step from lesson to lesson (`‹ ›`, or "Pick a lesson" under "⋯"), mark attendance,
///    put grades, write the topic and the homework in the lesson sheet, save once;
///  - the month (the lesson block, for a subgroup "by dates"): all of it as a table; a cell is
///    edited in a sheet and saved at once. The month is picked from the title; the calendar button marks past lessons as held.
/// Opened inside the shell, under the bottom bar.
///
/// The student sees it too, read-only: what may be changed is decided by the lesson itself
/// (`canEdit`), the role and the center's subscription (see `isJournalEditable`).
class GroupJournalScreen extends ConsumerStatefulWidget {
  const GroupJournalScreen({
    super.key,
    required this.groupId,
    this.initialLessonId,
    this.initialDate,
  });

  final int groupId;
  final int? initialLessonId;
  final DateTime? initialDate;

  @override
  ConsumerState<GroupJournalScreen> createState() => _GroupJournalScreenState();
}

class _GroupJournalScreenState extends ConsumerState<GroupJournalScreen> {
  int get groupId => widget.groupId;

  @override
  void initState() {
    super.initState();
    final lessonId = widget.initialLessonId;
    final date = widget.initialDate;
    if (lessonId != null || date != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(journalNavProvider(groupId).notifier)
            .openTarget(lessonId: lessonId, date: date);
      });
    }
  }

  /// Pull to refresh: months and blocks, the lessons of the period and what is on screen (the table, or the
  /// lesson of the day). Unsaved changes are not touched, they live in the draft.
  Future<void> _refresh() async {
    final view = ref.read(journalNavProvider(groupId)).view;
    final period = ref.read(journalActivePeriodProvider(groupId)).value;
    final lesson = ref.read(journalActiveLessonProvider(groupId)).value;
    ref.invalidate(journalMonthsProvider(groupId));
    ref.invalidate(journalBlocksProvider(groupId));
    ref.invalidate(journalLessonsProvider);

    try {
      if (view == JournalView.month) {
        if (period == null) return;
        final _ = await ref.refresh(
          journalGridProvider((groupId: groupId, period: period)).future,
        );
      } else {
        if (lesson == null) return;
        final _ = await ref.refresh(
          journalDayProvider((groupId: groupId, lessonId: lesson.id)).future,
        );
      }
    } on Object {
      // The screen shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(
      journalNavProvider(groupId).select((state) => state.view),
    );
    final isDay = view == JournalView.day;
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).value;
    // Only the day keeps unsaved changes; the month table saves a cell at once.
    final hasUnsaved =
        isDay &&
        lesson != null &&
        ref.watch(
          // Changes that wait in the offline queue are safe: leaving does not lose them.
          journalDraftProvider((groupId: groupId, lessonId: lesson.id))
              .select((draft) => draft.isDirty),
        );
    final offline = ref.watch(isOnlineProvider).value == false;
    final queued = ref.watch(journalOutboxCountProvider) > 0;
    final viewer = isJournalViewer(ref);

    return LeaveGuardScope(
      // The bottom bar: leaving this way would drop the draft without a word.
      onLeaveRequested: () async =>
          !hasUnsaved ||
          await confirmDiscardJournalChanges(context, ref, groupId),
      child: PopScope(
        // Back with unsaved changes asks first; the dialog's "Leave" pops by hand.
        canPop: !hasUnsaved,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final leave = await confirmDiscardJournalChanges(
            context,
            ref,
            groupId,
          );
          if (leave && context.mounted) context.pop();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            leadingWidth: AppBackButton.width,
            centerTitle: true,
            title: JournalTitle(groupId: groupId),
            actions: [
              if (!isDay) JournalUnmarkedButton(groupId: groupId),
              JournalMoreButton(groupId: groupId),
            ],
          ),
          body: AppRefresh(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s2,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              children: [
                // Slides open when the network goes and closes when it is back.
                AppReveal(
                  child: switch ((viewer, offline || queued)) {
                    // A student only reads: no queue of marks, the journal waits for the network.
                    (true, _) when offline => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                      child: OfflineBanner(
                        message: context.l10n.journalOfflineViewer,
                      ),
                    ),
                    (false, true) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                      child: OfflineBanner(
                        message: offline
                            ? (isDay
                                  ? context.l10n.journalOffline
                                  : context.l10n.journalOfflineMonth)
                            : context.l10n.journalSavedLater,
                        hint: isDay ? context.l10n.journalQueueWaiting : null,
                      ),
                    ),
                    _ => null,
                  },
                ),
                AppStateFade(
                  state: view,
                  child: isDay
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            JournalDayNav(groupId: groupId),
                            const SizedBox(height: AppSpacing.s3),
                            JournalDayBody(groupId: groupId),
                          ],
                        )
                      : JournalMonthBody(groupId: groupId),
                ),
              ],
            ),
          ),
          bottomNavigationBar: JournalSaveBar(groupId: groupId, visible: isDay),
        ),
      ),
    );
  }
}
