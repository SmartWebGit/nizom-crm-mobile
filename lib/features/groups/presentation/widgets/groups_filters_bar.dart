import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// The search box above the groups list and, for staff, the course and mentor filters. The status is picked by
/// the folder tabs under it.
class GroupsFiltersBar extends ConsumerWidget {
  const GroupsFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(groupsFilterProvider);
    final controller = ref.read(groupsFilterProvider.notifier);
    final role = ref.watch(currentRoleProvider);
    // A mentor and a student have a handful of groups: a course filter would only be noise.
    final staff = role != Role.mentor && role != Role.student;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: l10n.groupsSearchHint,
            onChanged: controller.setSearch,
          ),
          if (staff) ...[
            const SizedBox(height: AppSpacing.s2),
            // While the options load (or fail) a chip simply has none; the list works.
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                FilterOptionChip<int>(
                  title: l10n.filterCourse,
                  value: filter.courseId,
                  options: [
                    for (final course
                        in ref.watch(courseOptionsProvider).value ??
                            const <CourseOption>[])
                      FilterOption<int>(value: course.id, label: course.name),
                  ],
                  onChanged: controller.setCourse,
                ),
                FilterOptionChip<int>(
                  title: l10n.filterMentor,
                  value: filter.mentorId,
                  options: [
                    for (final mentor
                        in ref.watch(mentorOptionsProvider).value ??
                            const <MentorOption>[])
                      FilterOption<int>(
                        value: mentor.id,
                        label: mentor.fullName,
                      ),
                  ],
                  onChanged: controller.setMentor,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
