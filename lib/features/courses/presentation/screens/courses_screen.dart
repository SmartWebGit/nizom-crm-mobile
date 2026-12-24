import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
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
    final page = ref.watch(coursesProvider);
    final total = page.shownTotal;
    final mayCreate = can(
      ref.watch(currentRoleProvider),
      AppAction.coursesCreate,
    );

    return AppListScreen(
      title: l10n.coursesTitle,
      subtitle: total == null ? null : l10n.coursesCount(total),
      onAdd: mayCreate ? () => CourseFormSheet.create(context) : null,
      addTooltip: l10n.coursesCreateTitle,
      filters: const CoursesFiltersBar(),
      list: PagedListView<Course>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.coursesEmpty,
        placeholder: _skeletonCourse,
        onRefresh: () => ref.refresh(coursesProvider.future),
        onLoadMore: () => ref.read(coursesProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, course) => CourseListRow(
          course: course,
          skeleton: identical(course, _skeletonCourse),
        ),
      ),
    );
  }
}
