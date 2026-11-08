import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// Search box and the Status / Course filters above the groups list.
class GroupsFiltersBar extends ConsumerWidget {
  const GroupsFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(groupsFilterProvider);
    final controller = ref.read(groupsFilterProvider.notifier);
    // While courses load (or fail) the course chip simply has no options; the list still works.
    final courses = ref.watch(courseOptionsProvider).valueOrNull ?? const [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: SearchField(
            hint: l10n.groupsSearchHint,
            onChanged: controller.setSearch,
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            children: [
              FilterOptionChip<GroupStatus>(
                title: l10n.filterStatus,
                value: filter.status,
                options: [
                  for (final status in GroupStatus.values)
                    FilterOption(value: status, label: status.label(l10n)),
                ],
                onChanged: controller.setStatus,
              ),
              const SizedBox(width: AppSpacing.s2),
              FilterOptionChip<int>(
                title: l10n.filterCourse,
                value: filter.courseId,
                options: [
                  for (final course in courses)
                    FilterOption(value: course.id, label: course.name),
                ],
                onChanged: controller.setCourse,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
