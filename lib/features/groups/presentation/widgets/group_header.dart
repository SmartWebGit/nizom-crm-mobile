import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_heading.dart';

/// Top of the group screen (DESIGN.md, "Группа"): the name in 26/800 and "course · room · 14
/// students" under it. Anyone but a mentor also sees who teaches (a mentor knows it is them).
class GroupHeader extends ConsumerWidget {
  const GroupHeader({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final course = group.isCluster
        ? l10n.groupClusterSubgroup
        : group.courseName;
    final facts = [
      ?course,
      ?group.classroom?.name,
      l10n.studentsCount(group.currentStudentsCount),
    ].join(' · ');
    final showTeacher =
        ref.watch(currentRoleProvider) != Role.mentor &&
        group.mentor.fullName.isNotEmpty;

    return CoverHeading(
      imageUrl: group.imageUrl,
      icon: LucideIcons.usersRound,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(group.name, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.s1),
          Text(facts, style: muted),
          if (showTeacher) ...[
            const SizedBox(height: AppSpacing.s1 / 2),
            Text(group.mentor.fullName, style: muted),
          ],
        ],
      ),
    );
  }
}
