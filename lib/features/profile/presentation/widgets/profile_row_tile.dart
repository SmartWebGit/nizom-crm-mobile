import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One row inside a profile section card: a 36×36 tinted icon tile on the left, a title, and an
/// optional value or chevron on the right.
class ProfileRowTile extends StatelessWidget {
  const ProfileRowTile({
    super.key,
    required this.leadingIcon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    this.titleColor,
    this.trailingText,
    this.showChevron = false,
    this.onTap,
    this.enabled = true,
  });

  /// Left inset of a divider between two rows: starts under the title text, not at the card edge.
  static const double dividerIndent =
      AppSpacing.s4 + AppSizes.chip + AppSpacing.s3;

  final IconData leadingIcon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final Color? titleColor;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final effectiveTitleColor =
        titleColor ?? (enabled ? scheme.onSurface : scheme.onSurfaceVariant);

    return InkWell(
      onTap: enabled ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s2,
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.chip,
                height: AppSizes.chip,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: AppRadius.mdBorder,
                ),
                child: Icon(leadingIcon, size: 20, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.s3),
              // Two lines: Tajik titles are long ("Иваз кардани почтаи электронӣ") and must not be cut.
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: effectiveTitleColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Short value (the app version). Not `Flexible`: it would split the free width with
              // the title and cut the title while there is still room.
              if (trailingText != null) ...[
                const SizedBox(width: AppSpacing.s2),
                Text(
                  trailingText!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  textAlign: TextAlign.end,
                ),
              ],
              if (showChevron) ...[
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
