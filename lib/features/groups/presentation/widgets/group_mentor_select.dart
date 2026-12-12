import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

/// The group's mentor, picked among the active ones (a dismissed teacher cannot take a group;
/// the group's own mentor stays in the list even if dismissed). A mentor without a payroll contract in force stays in the list, marked "no
/// contract" (the docs ask not to hide them), and picking one shows why the group cannot get them.
/// [current] keeps the group's mentor in the list while it loads or if it is not there, and is not
/// refused for a lapsed contract: the server checks only a new mentor's contract.
class GroupMentorSelect extends ConsumerWidget {
  const GroupMentorSelect({
    super.key,
    required this.value,
    required this.onChanged,
    this.current,
    this.missing = false,
    this.enabled = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final GroupMentor? current;

  /// The form was sent without a mentor.
  final bool missing;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mentors =
        ref.watch(activeMentorOptionsProvider).value ?? const <MentorOption>[];
    final own = current;
    final withoutContract = {
      for (final mentor in mentors)
        if (!mentor.hasActiveContract) mentor.id,
    };

    return AppSelect<int>(
      label: l10n.groupMentor,
      labelAbove: true,
      hint: l10n.groupFormPick,
      enabled: enabled,
      options: [
        if (own != null &&
            own.id > 0 &&
            !mentors.any((mentor) => mentor.id == own.id))
          AppSelectOption(value: own.id, label: own.fullName),
        for (final mentor in mentors)
          AppSelectOption(
            value: mentor.id,
            label: mentor.hasActiveContract
                ? mentor.fullName
                : l10n.groupFormNoContract(mentor.fullName),
          ),
      ],
      value: value,
      onChanged: onChanged,
      errorText: value != own?.id && withoutContract.contains(value)
          ? l10n.groupFormMentorNoContract
          : missing && value == null
          ? l10n.groupFormMentorMissing
          : null,
    );
  }
}
