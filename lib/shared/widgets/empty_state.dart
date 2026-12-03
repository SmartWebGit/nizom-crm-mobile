import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/state_icon_tile.dart';

/// Nothing to show (DESIGN.md, "Состояния"): a grey icon tile with an edge, a calm 18/800 line,
/// an optional muted [hint] ("Следующий — завтра в 10:00") and an optional outline action
/// ("Открыть расписание"). It sits on a white card, as on the canvas: on the grey screen the grey
/// tile would be invisible.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.message,
    this.icon = LucideIcons.inbox,
    this.hint,
    this.actionLabel,
    this.onAction,
    this.framed = true,
  });

  /// Falls back to "No data".
  final String? message;
  final IconData icon;
  final String? hint;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// `false` where the surface is already white (a sheet, a card, the panel under folder tabs):
  /// no second card around it.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StateIconTile(icon: icon),
          const SizedBox(height: AppSpacing.s3),
          Text(
            message ?? context.l10n.noData,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          if (hint != null) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: actionLabel!,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              expanded: false,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
    return Center(
      child: framed
          ? AppCard(
              padding: EdgeInsets.zero,
              child: SizedBox(width: double.infinity, child: content),
            )
          : content,
    );
  }
}
