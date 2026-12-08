import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/state_icon_tile.dart';

/// A failed load (DESIGN.md, "Состояния"): a soft red icon tile, the reason ("что случилось + что
/// делать") and, when [onRetry] is given, the blue "Повторить". Never leave a screen blank on error.
/// [title] is the short headline above the reason ("Не удалось загрузить журнал").
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.title,
  });

  final String message;
  final VoidCallback? onRetry;
  final String? title;

  /// The retry sound, then [onRetry].
  void _retry() {
    AppSounds.retry();
    onRetry?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StateIconTile(icon: LucideIcons.circleAlert, error: true),
            const SizedBox(height: AppSpacing.s3),
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.s1),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: title == null
                  ? textTheme.titleSmall
                  : textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.s4),
              AppButton(
                label: context.l10n.retry,
                size: AppButtonSize.medium,
                expanded: false,
                onPressed: _retry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
