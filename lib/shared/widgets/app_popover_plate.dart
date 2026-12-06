import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The card a popover is drawn on: rounded, with a thin border and a shadow under it.
class AppPopoverPlate extends StatelessWidget {
  const AppPopoverPlate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: colors.card,
      elevation: 12,
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s3,
          AppSpacing.s1h,
          AppSpacing.s3,
          AppSpacing.s3,
        ),
        child: child,
      ),
    );
  }
}
