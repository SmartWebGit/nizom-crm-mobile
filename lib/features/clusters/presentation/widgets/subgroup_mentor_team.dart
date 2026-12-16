import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// "Mentors" of a subgroup: the team in order, the first is the main one. A row is made main or
/// taken off; the picker under them adds one to the end. Nothing is sent until the form is saved.
class SubgroupMentorTeam extends ConsumerWidget {
  const SubgroupMentorTeam({
    super.key,
    required this.team,
    required this.onChanged,
    this.missing = false,
    this.enabled = true,
  });

  final List<GroupMentor> team;
  final ValueChanged<List<GroupMentor>> onChanged;
  final bool missing;
  final bool enabled;

  void _makeMain(int index) =>
      onChanged([team[index], ...team]..removeAt(index + 1));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final options =
        ref.watch(activeMentorOptionsProvider).value ?? const <MentorOption>[];
    final taken = {for (final mentor in team) mentor.id};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.clustersSubgroupMentors),
        const SizedBox(height: AppSpacing.s1),
        Text(
          missing && team.isEmpty
              ? l10n.clustersSubgroupMentorsMissing
              : l10n.clustersSubgroupMentorsHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: missing && team.isEmpty
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        for (final (index, mentor) in team.indexed) ...[
          AppTile(
            title: mentor.fullName,
            subtitle: index == 0
                ? l10n.clustersSubgroupMentorMain
                : l10n.clustersSubgroupMakeMain,
            state: index == 0 ? TileState.selected : TileState.normal,
            leading: UserAvatar(name: mentor.fullName, id: mentor.id),
            showChevron: false,
            onTap: index == 0 || !enabled ? null : () => _makeMain(index),
            trailing: AppIconButton(
              icon: LucideIcons.x,
              variant: AppIconButtonVariant.secondary,
              tooltip: l10n.groupMentorRemove,
              onPressed: enabled
                  ? () => onChanged([...team]..removeAt(index))
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.s1h),
        ],
        AppSelect<int>(
          label: l10n.groupMentorsAdd,
          hint: l10n.groupFormPick,
          labelAbove: true,
          enabled: enabled,
          options: [
            for (final option in options)
              if (!taken.contains(option.id))
                AppSelectOption(value: option.id, label: option.fullName),
          ],
          value: null,
          onChanged: (id) {
            final option = options.where((o) => o.id == id).firstOrNull;
            if (option == null) return;
            onChanged([
              ...team,
              GroupMentor(id: option.id, fullName: option.fullName),
            ]);
          },
        ),
      ],
    );
  }
}
