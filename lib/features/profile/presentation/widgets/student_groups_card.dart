import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_card_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_list_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// "My groups" of the student: up to three current groups (all of them in a sheet), and the past
/// ones folded under "Past groups (N)".
class StudentGroupsCard extends StatefulWidget {
  const StudentGroupsCard({
    super.key,
    required this.groups,
    this.title,
    this.forSelf = false,
  });

  /// Current and past together; the card splits them.
  final List<StudentGroupOverviewItem> groups;

  /// The card's title; "My groups" (the student about himself) when not given.
  final String? title;

  /// The student looks at his own groups: see [StudentGroupRow.forSelf].
  final bool forSelf;

  @override
  State<StudentGroupsCard> createState() => _StudentGroupsCardState();
}

class _StudentGroupsCardState extends State<StudentGroupsCard> {
  bool _showPast = false;

  static const int _previewCount = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = widget.title ?? l10n.mentorMyGroups;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = widget.groups
        .where((g) => g.isActiveMembership)
        .toList(growable: false);
    final past = widget.groups
        .where((g) => !g.isActiveMembership)
        .toList(growable: false);
    final preview = current.take(_previewCount).toList(growable: false);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileCardHeader(
            title: title,
            onShowAll: current.length > _previewCount
                ? () => showProfileListSheet(
                    context,
                    title: title,
                    items: current,
                    itemBuilder: (_, group) =>
                        StudentGroupRow(group: group, forSelf: widget.forSelf),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.s3),
          if (preview.isEmpty)
            Text(
              l10n.studentNoActiveGroups,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            for (var i = 0; i < preview.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.s4),
              StudentGroupRow(group: preview[i], forSelf: widget.forSelf),
            ],
          if (past.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s3),
            InkWell(
              enableFeedback: false,
              borderRadius: AppRadius.smBorder,
              onTap: () => setState(() => _showPast = !_showPast),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showPast
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    Flexible(
                      child: Text(
                        l10n.studentPastGroups(past.length),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showPast) ...[
              const SizedBox(height: AppSpacing.s2),
              for (var i = 0; i < past.length; i++) ...[
                if (i > 0) const Divider(height: AppSpacing.s4),
                StudentGroupRow(group: past[i], forSelf: widget.forSelf),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
