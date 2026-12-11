import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// The group's course, from the branch's courses. [current] keeps the edited group's course in the
/// list while it loads or if it is not there.
class GroupCourseSelect extends ConsumerWidget {
  const GroupCourseSelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.current,
    this.missing = false,
    this.enabled = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final Group? current;

  /// The form was sent without a course.
  final bool missing;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final courses =
        ref.watch(courseOptionsProvider).value ?? const <CourseOption>[];
    final ownId = current?.courseId;
    final ownName = current?.courseName;

    return AppSelect<int>(
      label: l10n.groupFormCourse,
      labelAbove: true,
      hint: l10n.groupFormPick,
      enabled: enabled,
      options: [
        if (ownId != null &&
            ownName != null &&
            !courses.any((course) => course.id == ownId))
          AppSelectOption(value: ownId, label: ownName),
        for (final course in courses)
          AppSelectOption(value: course.id, label: course.name),
      ],
      value: value,
      onChanged: onChanged,
      errorText: missing && value == null ? l10n.groupFormCourseMissing : null,
    );
  }
}
