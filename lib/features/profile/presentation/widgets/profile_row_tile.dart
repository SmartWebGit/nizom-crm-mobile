import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One row of the profile list: an icon on a tinted tile, a title, an optional value at the end,
/// and a chevron when it opens something. Without [onTap] the row is greyed and has no chevron.
class ProfileRowTile extends StatelessWidget {
  const ProfileRowTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    this.trailingText,
    this.onTap,
  });

  /// Left inset of a divider between two rows: starts under the title text, not at the card edge.
  static const double dividerIndent =
      AppSpacing.s3 + AppSizes.chip + AppSpacing.s3;

  final IconData icon;

  /// Color of the icon and (tinted) of its tile.
  final SubjectColor tone;
  final String title;

  /// The picked value (a center name). Drawn at the end of the row, next to the chevron.
  final String? trailingText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final enabled = onTap != null;

    final label = Text(
      title,
      // Two lines: Tajik titles are long ("Иваз кардани почтаи электронӣ") and must not be cut.
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall?.copyWith(
        color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
      ),
    );

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.chip,
                height: AppSizes.chip,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.tinted(tone.color),
                  borderRadius: AppRadius.mdBorder,
                ),
                child: Icon(icon, size: 20, color: tone.text),
              ),
              const SizedBox(width: AppSpacing.s3),
              // With a value the title takes only its own width and the value the rest, so the
              // value ends at the chevron. Two flexible children would split the row in halves.
              if (trailingText == null)
                Expanded(child: label)
              else ...[
                label,
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    trailingText!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
              if (enabled) ...[
                const SizedBox(width: AppSpacing.s2),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
