import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_option.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classroom_options_provider.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// The group's classroom, optional: the branch's active classrooms, and the first row takes the
/// classroom off. [current] stays in the list even if it was switched off since.
class GroupClassroomSelect extends ConsumerWidget {
  const GroupClassroomSelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.current,
    this.enabled = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final GroupClassroom? current;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rooms =
        ref.watch(classroomOptionsProvider).value ?? const <ClassroomOption>[];
    final own = current;

    return AppSelect<int>(
      label: l10n.groupFormClassroom,
      labelAbove: true,
      hint: l10n.groupNoClassroom,
      clearLabel: l10n.groupNoClassroom,
      enabled: enabled,
      options: [
        if (own != null &&
            !rooms.any((room) => room.id == own.id && room.isActive))
          AppSelectOption(value: own.id, label: own.name),
        for (final room in rooms)
          if (room.isActive) AppSelectOption(value: room.id, label: room.name),
      ],
      value: value,
      onChanged: onChanged,
    );
  }
}
