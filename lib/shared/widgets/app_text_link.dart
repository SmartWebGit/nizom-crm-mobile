import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// [AppButtonVariant.text]: a plain link in the accent color, no face and no edge.
class AppTextLink extends StatelessWidget {
  const AppTextLink({super.key, required this.button});

  final AppButton button;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final size = button.size;
    final enabled = button.onPressed != null && !button.loading;
    return TextButton(
      onPressed: enabled ? button.onPressed : null,
      style: TextButton.styleFrom(
        foregroundColor: colors.primaryText,
        minimumSize: Size(
          button.expanded ? double.infinity : 0,
          size.height < AppSizes.minTouch ? AppSizes.minTouch : size.height,
        ),
        padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
        shape: RoundedRectangleBorder(borderRadius: size.borderRadius),
        textStyle: switch (size) {
          AppButtonSize.large => textTheme.labelLarge,
          AppButtonSize.medium => textTheme.titleSmall,
          AppButtonSize.small => textTheme.labelMedium,
        },
      ),
      child: button.loading
          ? SizedBox(
              width: size.iconSize,
              height: size.iconSize,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.primaryText,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (button.icon != null) ...[
                  Icon(button.icon, size: size.iconSize),
                  const SizedBox(width: AppSpacing.s2),
                ],
                Flexible(
                  child: Text(
                    button.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );
  }
}
