import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level_label.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The search by name and the chips above the applications, as the web's filters: status,
/// course, preferred time, level.
class CandidatesFiltersBar extends ConsumerWidget {
  const CandidatesFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(candidatesStatusFilterProvider);
    final courseId = ref.watch(candidatesCourseProvider);
    final time = ref.watch(candidatesTimeProvider);
    final level = ref.watch(candidatesLevelProvider);
    final courses =
        ref.watch(courseOptionsProvider).value ?? const <CourseOption>[];
    // "New" is where the list opens, so "Reset" brings the status back to it.
    final isSet =
        status != CandidateStatus.fresh ||
        courseId != null ||
        time != null ||
        level != null;

    return AppFilterBar(
      searchHint: l10n.candidatesSearchHint,
      onSearch: ref.read(candidatesSearchProvider.notifier).set,
      onReset: isSet
          ? () {
              ref
                  .read(candidatesStatusFilterProvider.notifier)
                  .set(CandidateStatus.fresh);
              ref.read(candidatesCourseProvider.notifier).set(null);
              ref.read(candidatesTimeProvider.notifier).set(null);
              ref.read(candidatesLevelProvider.notifier).set(null);
            }
          : null,
      chips: [
        FilterOptionChip<CandidateStatus>(
          title: l10n.filterStatus,
          value: status,
          options: [
            for (final value in CandidateStatus.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(candidatesStatusFilterProvider.notifier).set,
        ),
        FilterOptionChip<int>(
          title: l10n.filterCourse,
          value: courseId,
          options: [
            for (final course in courses)
              FilterOption(value: course.id, label: course.name),
          ],
          onChanged: ref.read(candidatesCourseProvider.notifier).set,
        ),
        FilterOptionChip<PreferredTime>(
          title: l10n.candidatePreferredTime,
          value: time,
          options: [
            for (final value in PreferredTime.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(candidatesTimeProvider.notifier).set,
        ),
        FilterOptionChip<KnowledgeLevel>(
          title: l10n.candidateLevel,
          value: level,
          options: [
            for (final value in KnowledgeLevel.values)
              FilterOption(value: value, label: value.label(l10n)),
          ],
          onChanged: ref.read(candidatesLevelProvider.notifier).set,
        ),
      ],
    );
  }
}
