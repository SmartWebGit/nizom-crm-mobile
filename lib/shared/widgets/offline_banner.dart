import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// "Нет интернета · сохраним, когда связь появится" (DESIGN.md, "Состояния · Офлайн"): a soft amber
/// strip with a crossed-out wifi icon. [hint] is a second muted line ("Журнал можно заполнять без
/// связи…"). Shown while the phone has no network or changes wait in the queue.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.message, this.hint});

  final String message;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final soft = context.appColors.soft(AppTone.warning);
    final textTheme = Theme.of(context).textTheme;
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.wifiOff, size: 18, color: soft.foreground),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: soft.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (hint != null)
                    Text(
                      hint!,
                      style: textTheme.bodySmall?.copyWith(
                        color: soft.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
