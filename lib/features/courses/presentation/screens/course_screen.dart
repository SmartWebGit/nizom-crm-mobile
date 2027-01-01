import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_income.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/courses_providers.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_group_row.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_income_block.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_more_button.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_facts_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_heading.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A course's card for the branch's staff: the name and status, the price, months, branch and
/// description, this month's money so far and the course's groups (a tap opens one); "⋯" edits
/// and deletes.
class CourseScreen extends ConsumerWidget {
  const CourseScreen({super.key, required this.courseId});

  final int courseId;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(courseGroupsProvider(courseId))
      ..invalidate(courseIncomeProvider(courseId));
    try {
      final _ = await ref.refresh(courseDetailProvider(courseId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  List<PersonFact> _facts(AppLocalizations l10n, Course course) {
    final price = course.price;
    final months = course.durationInMonth;
    return [
      (
        icon: LucideIcons.wallet,
        label: l10n.coursesFieldPrice,
        value: price == null ? null : formatTjs(price),
      ),
      (
        icon: LucideIcons.calendarRange,
        label: l10n.coursesFieldMonths,
        value: months == null ? null : l10n.coursesMonths(months),
      ),
      (
        icon: LucideIcons.building2,
        label: l10n.fieldCenter,
        value: course.centerName,
      ),
      (
        icon: LucideIcons.fileText,
        label: l10n.coursesFieldDescription,
        value: course.description,
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (courseId <= 0) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          leadingWidth: AppBackButton.width,
          title: Text(l10n.coursesCardTitle),
        ),
        body: EmptyState(message: l10n.errorNotFound),
      );
    }
    final theme = Theme.of(context);
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final detail = ref.watch(courseDetailProvider(courseId));
    final course = detail.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.coursesCardTitle),
        actions: [
          if (course != null && CourseMoreButton.visibleFor(ref))
            CourseMoreButton(course: course),
        ],
      ),
      body: AsyncValueView<Course>(
        value: detail,
        onRetry: () => ref.invalidate(courseDetailProvider(courseId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (course) {
          final status = course.status;
          return AppRefresh(
            onRefresh: () => _refresh(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: context.screenPadding,
              children: [
                CoverHeading(
                  imageUrl: course.imageUrl,
                  icon: LucideIcons.graduationCap,
                  child: Text(
                    course.name,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (status != null) ...[
                  gap,
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StatusBadge(
                      label: status.label(l10n),
                      tone: status.tone,
                    ),
                  ),
                ],
                sectionGap,
                PersonFactsCard(facts: _facts(l10n, course)),
                sectionGap,
                SectionDivider(label: l10n.coursesThisMonth),
                gap,
                AsyncBlock<CourseIncome?>(
                  value: ref.watch(courseIncomeProvider(courseId)),
                  onRetry: () => ref.invalidate(courseIncomeProvider(courseId)),
                  isSecondary: true,
                  loading: const SkeletonTileList(itemCount: 2, avatar: false),
                  data: (income) => CourseIncomeBlock(income: income),
                ),
                sectionGap,
                SectionDivider(label: l10n.coursesGroups),
                gap,
                AsyncBlock<List<Group>>(
                  value: ref.watch(courseGroupsProvider(courseId)),
                  onRetry: () => ref.invalidate(courseGroupsProvider(courseId)),
                  isEmpty: (groups) => groups.isEmpty,
                  emptyMessage: l10n.coursesGroupsEmpty,
                  emptyIcon: LucideIcons.usersRound,
                  loading: const SkeletonTileList(itemCount: 2, avatar: false),
                  data: (groups) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final group in groups)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s1h,
                          ),
                          child: CourseGroupRow(group: group),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
