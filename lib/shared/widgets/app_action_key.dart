import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// A quick action: a key with a coloured icon over a short name ("New student", "Debtors"). One
/// press takes the person into the work, as the web's shortcuts on the home page do. The name takes
/// up to two lines. Several go into an [AppActionGrid], which makes the keys of a row equally tall.
class AppActionKey extends StatelessWidget {
  const AppActionKey({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tone = AppTone.info,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// The colour of the icon tile, so the eye finds money, people and study apart.
  final AppTone tone;

  /// The centre's subscription is paused: a grey lock instead of the icon, and a tap explains why in
  /// a toast (as `AppButton.locked`).
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final face = context.appColors.tile(TileState.normal);
    final soft = context.appColors.soft(locked ? AppTone.neutral : tone);
    return EdgePressable(
      onTap: locked
          ? () =>
                ScaffoldMessenger.of(context)
                    .showWarning(context.l10n.subscriptionReadOnlyBanner)
          : onTap,
      face: face.fill,
      edge: face.edge,
      border: face.border,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s1h,
          vertical: AppSpacing.s2h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AppIconSquare(
                icon: locked ? LucideIcons.lock : icon,
                background: soft.background,
                foreground: soft.foreground,
              ),
            ),
            const SizedBox(height: AppSpacing.s1h),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: locked ? theme.colorScheme.onSurfaceVariant : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
