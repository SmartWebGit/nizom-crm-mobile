import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/students_filter_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/students_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The search and the chips above the staff's students, as the web's filters: status, payment,
/// group, course, gender, age, the year of birth. While the options of a chip load (or fail) it
/// simply has none.
class StudentsFiltersBar extends ConsumerWidget {
  const StudentsFiltersBar({super.key});

  /// The ages the years of birth are offered for: from a toddler to a grown-up student.
  static const int _youngest = 3;
  static const int _oldest = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(studentsFilterProvider);
    final controller = ref.read(studentsFilterProvider.notifier);
    final thisYear = dushanbeNow().year;
    final groups =
        ref.watch(groupOptionsProvider).value ?? const <GroupOption>[];
    final courses =
        ref.watch(courseOptionsProvider).value ?? const <CourseOption>[];

    return AppFilterBar(
      searchHint: l10n.studentsSearchHint,
      onSearch: ref.read(myStudentsSearchProvider.notifier).set,
      onReset: filter.isSet ? controller.reset : null,
      chips: [
        FilterOptionChip<GroupStatus>(
          title: l10n.filterStatus,
          value: filter.status,
          options: [
            for (final status in GroupStatus.values)
              FilterOption(value: status, label: status.label(l10n)),
          ],
          onChanged: controller.setStatus,
        ),
        FilterOptionChip<PaymentStatus>(
          title: l10n.filterPayment,
          value: filter.payment,
          options: [
            for (final status in PaymentStatusLabel.studentValues)
              FilterOption(value: status, label: status.label(l10n)),
          ],
          onChanged: controller.setPayment,
        ),
        FilterOptionChip<int>(
          title: l10n.filterGroup,
          value: filter.groupId,
          options: [
            for (final group in groups)
              FilterOption(value: group.id, label: group.name),
          ],
          onChanged: controller.setGroup,
        ),
        FilterOptionChip<int>(
          title: l10n.filterCourse,
          value: filter.courseId,
          options: [
            for (final course in courses)
              FilterOption(value: course.id, label: course.name),
          ],
          onChanged: controller.setCourse,
        ),
        FilterOptionChip<Gender>(
          title: l10n.filterGender,
          value: filter.gender,
          options: [
            for (final gender in Gender.values)
              FilterOption(value: gender, label: gender.label(l10n)),
          ],
          onChanged: controller.setGender,
        ),
        FilterOptionChip<StudentAgeRange>(
          title: l10n.filterAge,
          value: filter.age,
          options: [
            for (final range in StudentAgeRange.values)
              FilterOption(value: range, label: range.label(l10n)),
          ],
          onChanged: controller.setAge,
        ),
        FilterOptionChip<int>(
          title: l10n.filterBirthYear,
          value: filter.birthYear,
          options: [
            for (var age = _youngest; age <= _oldest; age++)
              FilterOption(
                value: thisYear - age,
                label: l10n.studentBirthYear('${thisYear - age}'),
              ),
          ],
          onChanged: controller.setBirthYear,
        ),
      ],
    );
  }
}
