import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// "‹ [November 2026 ▾] ›": a step back, the period as a grey key, a step forward. The calendar
/// sheet and the period of a report screen share it. A tap on the key opens a bigger choice (the
/// months, the years); the text slides in from the side of the step ([titleValue] tells which).
///
/// A `null` [onPrevious] / [onNext] greys its arrow out; with [showArrows] off they are hidden
/// and keep their place.
class AppPeriodHeader<T extends Comparable<dynamic>> extends StatelessWidget {
  const AppPeriodHeader({
    super.key,
    required this.title,
    required this.titleValue,
    required this.titleAction,
    required this.onTitleTap,
    required this.onPrevious,
    required this.onNext,
    required this.previousTooltip,
    required this.nextTooltip,
    this.titleIcon = LucideIcons.chevronDown,
    this.showArrows = true,
    this.titleGroup,
  });

  final String title;

  /// What [title] shows (a month, a year): a bigger one slides in from the right.
  final T titleValue;

  /// What kind of value [titleValue] is; a new kind cross-fades instead of sliding.
  final Object? titleGroup;

  /// What a tap on the key does, for screen readers ("Choose a month and a year").
  final String titleAction;
  final VoidCallback? onTitleTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String previousTooltip;
  final String nextTooltip;
  final IconData titleIcon;
  final bool showArrows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final onTitleTap = this.onTitleTap;

    Widget arrow(IconData icon, String tooltip, VoidCallback? onPressed) =>
        Visibility(
          visible: showArrows,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: AppIconButton(
            icon: icon,
            tooltip: tooltip,
            onPressed: showArrows ? onPressed : null,
          ),
        );

    final label = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: AppSlideSwitcher<T>(
            value: titleValue,
            group: titleGroup,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        if (onTitleTap != null) ...[
          const SizedBox(width: AppSpacing.s1),
          Icon(titleIcon, size: 18, color: colors.primaryText),
        ],
      ],
    );

    return Row(
      children: [
        arrow(LucideIcons.chevronLeft, previousTooltip, onPrevious),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: onTitleTap == null
              ? SizedBox(
                  height: AppSizes.iconButtonMedium + AppSizes.edgeTile,
                  child: label,
                )
              : EdgePressable(
                  onTap: onTitleTap,
                  // Like the arrows beside it (white, with a border): a grey key is the colour of
                  // the screen in the light theme and cannot be seen on it.
                  face: colors.card,
                  edge: colors.border,
                  border: colors.border,
                  borderRadius: AppRadius.keyBorder,
                  semanticLabel: '$title. $titleAction',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                    ),
                    child: SizedBox(
                      height: AppSizes.iconButtonMedium,
                      child: label,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: AppSpacing.s2),
        arrow(LucideIcons.chevronRight, nextTooltip, onNext),
      ],
    );
  }
}
