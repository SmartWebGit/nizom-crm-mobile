import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/courses_providers.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_form_sheet.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_list_row.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/courses_filters_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonCourse = Course.fromJson(const {
  'courseName': 'Course name',
  'price': 450,
  'durationInMonth': 6,
});

/// "Courses" of the branch (from "More" → "Study"): a search by name, the status, and a row per
/// course with its price and months; a row opens the card, "+" adds a course.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final page = ref.watch(coursesProvider);
    final total = page.isLoading ? null : page.value?.totalRecords;
    final mayCreate = can(
      ref.watch(currentRoleProvider),
      AppAction.coursesCreate,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.coursesTitle),
            if (total != null)
              Text(
                l10n.coursesCount(total),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (mayCreate)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.coursesCreateTitle,
                onPressed: () => CourseFormSheet.create(context),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          const CoursesFiltersBar(),
          Expanded(
            child: PagedListView<Course>(
              value: page,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.coursesEmpty,
              placeholder: _skeletonCourse,
              onRefresh: () => ref.refresh(coursesProvider.future),
              onLoadMore: () => ref.read(coursesProvider.notifier).loadMore(),
              itemBuilder: (context, course) => CourseListRow(
                course: course,
                skeleton: identical(course, _skeletonCourse),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
