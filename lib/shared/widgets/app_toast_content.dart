import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The plate itself: dark, radius 12, a status icon and a 14/700 white line.
class AppToastContent extends StatelessWidget {
  const AppToastContent({
    super.key,
    required this.message,
    required this.kind,
    this.plain = false,
  });

  final String message;
  final AppTone kind;

  /// Inside a SnackBar (fallback): no plate of its own, the snack bar already is one.
  final bool plain;

  static IconData iconOf(AppTone kind) => switch (kind) {
    AppTone.success => LucideIcons.circleCheck,
    AppTone.error => LucideIcons.circleAlert,
    AppTone.warning => LucideIcons.triangleAlert,
    AppTone.info || AppTone.neutral => LucideIcons.info,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final color = switch (kind) {
      AppTone.success => colors.snackSuccess,
      AppTone.error => colors.snackError,
      AppTone.warning => colors.snackWarning,
      AppTone.info || AppTone.neutral => colors.snackInfo,
    };
    final row = Row(
      mainAxisSize: plain ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Icon(iconOf(kind), color: color, size: 20),
        const SizedBox(width: AppSpacing.s2),
        Flexible(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onInverseSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
    if (plain) return row;
    return Material(
      color: scheme.inverseSurface,
      elevation: 8,
      shadowColor: colors.shadow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.iconButtonMedium),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.s2h,
          ),
          child: row,
        ),
      ),
    );
  }
}
