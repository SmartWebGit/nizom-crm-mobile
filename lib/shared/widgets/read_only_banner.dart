import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// "Подписка центра приостановлена · только просмотр" (DESIGN.md, "Состояния"): a soft red strip
/// with a lock. Everything stays visible; buttons that change data are `AppButton(locked: true)`.
/// Shown when `isReadOnlyProvider` is true.
class ReadOnlyBanner extends StatelessWidget {
  const ReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final soft = context.appColors.soft(AppTone.error);
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: soft.background,
          borderRadius: AppRadius.mdBorder,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2h,
        ),
        child: Row(
          children: [
            Icon(LucideIcons.lock, size: 18, color: soft.foreground),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Text(
                context.l10n.subscriptionReadOnlyBanner,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: soft.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
