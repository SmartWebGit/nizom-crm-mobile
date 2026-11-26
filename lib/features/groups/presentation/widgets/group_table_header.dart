import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// THE COLUMN HEADERS of a group table in 11/700 (DESIGN.md, "Группа"): the first one over the
/// names, the others over [GroupMemberRow.columns].
class GroupTableHeader extends StatelessWidget {
  const GroupTableHeader({
    super.key,
    required this.first,
    this.columns = const [],
  });

  final String first;
  final List<String> columns;

  static const double columnWidth = 64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s3,
        AppSpacing.s3,
        AppSpacing.s3,
        AppSpacing.s1,
      ),
      child: Row(
        children: [
          Expanded(child: Text(first.toUpperCase(), style: style)),
          for (final column in columns)
            SizedBox(
              width: columnWidth,
              child: Text(
                column.toUpperCase(),
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}
