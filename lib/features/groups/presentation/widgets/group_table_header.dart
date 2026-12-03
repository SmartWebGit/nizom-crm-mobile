import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// THE COLUMN HEADERS of a group tab in 11/700 (DESIGN.md, "Группа"): the first one over the
/// names, the others over the right-hand cells of the rows, up to two lines ("ATTEND. / NOV").
class GroupTableHeader extends StatelessWidget {
  const GroupTableHeader({
    super.key,
    required this.first,
    this.columns = const [],
  });

  final String first;
  final List<String> columns;

  static const double columnWidth = 56;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      // The same side inset as the content of a row card, so the columns line up.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s3 + AppSizes.border,
        0,
        AppSpacing.s3 + AppSizes.border,
        AppSpacing.s1h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: Text(first.toUpperCase(), style: style)),
          for (final column in columns)
            SizedBox(
              width: columnWidth,
              child: Text(
                column.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}
