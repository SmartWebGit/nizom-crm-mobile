import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_entry.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_row.dart';

/// A student's groups: the current ones (three, the rest unfold in place) and the past ones folded
/// under "Past groups (N)".
class StudentGroupEntryList extends StatefulWidget {
  const StudentGroupEntryList({
    super.key,
    required this.groups,
    this.forSelf = false,
  });

  /// Current and past together, as the server sends them.
  final List<StudentGroupOverviewItem> groups;

  /// The student looks at their own groups: see [StudentGroupRow.forSelf].
  final bool forSelf;

  @override
  State<StudentGroupEntryList> createState() => _StudentGroupEntryListState();
}

class _StudentGroupEntryListState extends State<StudentGroupEntryList> {
  bool _showPast = false;

  Widget _rows(List<StudentGroupEntry> entries) => DeskPreviewList(
    showAllLabel: context.l10n.deskShowAll,
    rows: [
      for (final entry in entries)
        StudentGroupRow(entry: entry, forSelf: widget.forSelf),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final entries = studentGroupEntries(widget.groups);
    final current = [
      for (final entry in entries)
        if (entry.main.isActiveMembership) entry,
    ];
    final past = [
      for (final entry in entries)
        if (!entry.main.isActiveMembership) entry,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current.isEmpty)
          Text(
            l10n.studentNoActiveGroups,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          )
        else
          _rows(current),
        if (past.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s1),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InkWell(
              enableFeedback: false,
              borderRadius: AppRadius.smBorder,
              onTap: () => setState(() => _showPast = !_showPast),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showPast
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 18,
                      color: muted,
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    Flexible(
                      child: Text(
                        l10n.studentPastGroups(past.length),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_showPast) _rows(past),
        ],
      ],
    );
  }
}
