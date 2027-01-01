import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/unmarked/domain/unmarked_filter.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/widgets/unmarked_filters_bar.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/widgets/unmarked_lesson_row.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/widgets/unmarked_mark_bar.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonLesson = UnmarkedLesson.fromJson(const {
  'groupName': 'Group name',
  'mentorName': 'Mentor Full Name',
  'lessonDate': '2026-01-01',
});

/// "Unmarked lessons" of the branch (from "More" → "Study"): past lessons nobody marked held, so
/// their teachers are not paid for them yet; newest first, by period, group and teacher. A row
/// opens the group's journal; "Pick" in the header turns the rows into a choice and the panel at
/// the bottom marks the picked ones held at once, as the web does.
class UnmarkedLessonsScreen extends ConsumerStatefulWidget {
  const UnmarkedLessonsScreen({super.key, this.initialFilter});

  /// Opened from a teacher's salary: their lessons of that month.
  final UnmarkedFilter? initialFilter;

  @override
  ConsumerState<UnmarkedLessonsScreen> createState() =>
      _UnmarkedLessonsScreenState();
}

class _UnmarkedLessonsScreenState extends ConsumerState<UnmarkedLessonsScreen> {
  late bool _filterSet = widget.initialFilter == null;

  @override
  void initState() {
    super.initState();
    final filter = widget.initialFilter;
    if (filter == null) return;
    // Held by the screen: with no list on it yet, the filter would be dropped as soon as it is set.
    ref.listenManual(unmarkedFilterProvider, (_, _) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(unmarkedFilterProvider.notifier).set(filter);
      setState(() => _filterSet = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    // One frame: the list of the whole branch is not asked for before the link's filter is set.
    if (!_filterSet) return const Scaffold();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final needsBranch = ref.watch(unmarkedNeedsBranchProvider);
    final page = needsBranch ? null : ref.watch(unmarkedLessonsProvider);
    final total = page?.shownTotal;
    final picked = ref.watch(unmarkedSelectionProvider);
    final selection = ref.read(unmarkedSelectionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.unmarkedTitle),
            if (total != null)
              Text(
                l10n.unmarkedCount(total),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (!needsBranch && (picked != null || (total ?? 0) > 0))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: picked == null ? LucideIcons.listChecks : LucideIcons.x,
                tooltip: picked == null
                    ? l10n.unmarkedPick
                    : l10n.unmarkedPickCancel,
                onPressed: picked == null ? selection.start : selection.stop,
              ),
            ),
        ],
      ),
      bottomNavigationBar: needsBranch ? null : const UnmarkedMarkBar(),
      body: page == null
          ? ListView(
              padding: context.screenPadding,
              children: [
                EmptyState(
                  message: l10n.unmarkedPickBranch,
                  icon: LucideIcons.building2,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s2),
                const UnmarkedFiltersBar(),
                Expanded(
                  child: PagedListView<UnmarkedLesson>(
                    value: page,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenH,
                      AppSpacing.s3,
                      AppSpacing.screenH,
                      AppSpacing.s5,
                    ),
                    separatorHeight: AppSpacing.s1h,
                    emptyMessage: l10n.unmarkedEmpty,
                    placeholder: _skeletonLesson,
                    onRefresh: () =>
                        ref.refresh(unmarkedLessonsProvider.future),
                    onLoadMore: () =>
                        ref.read(unmarkedLessonsProvider.notifier).loadMore(),
                    itemBuilder: (context, lesson) => UnmarkedLessonRow(
                      lesson: lesson,
                      selecting: picked != null,
                      picked: picked?.contains(lesson.lessonId) ?? false,
                      onTap: identical(lesson, _skeletonLesson)
                          ? null
                          : picked != null
                          ? () => selection.toggle(lesson.lessonId)
                          : () => context.push(
                              AppRoutes.groupJournal(
                                lesson.groupId,
                                lessonId: lesson.lessonId,
                                date: lesson.lessonDate,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
