import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/courses_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// The search by name above the courses and the status ("All" clears it), as the web's filters.
class CoursesFiltersBar extends ConsumerWidget {
  const CoursesFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: l10n.coursesSearchHint,
            onChanged: ref.read(coursesSearchProvider.notifier).set,
          ),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              FilterOptionChip<GroupStatus>(
                title: l10n.filterStatus,
                value: ref.watch(coursesStatusProvider),
                options: [
                  for (final status in GroupStatus.values)
                    FilterOption(value: status, label: status.label(l10n)),
                ],
                onChanged: ref.read(coursesStatusProvider.notifier).set,
              ),
              FilterOptionChip<int>(
                title: l10n.coursesFilterDuration,
                value: ref.watch(coursesDurationProvider),
                options: [
                  for (final months in coursesDurationOptions)
                    FilterOption(
                      value: months,
                      label: l10n.coursesMonths(months),
                    ),
                ],
                onChanged: ref.read(coursesDurationProvider.notifier).set,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
