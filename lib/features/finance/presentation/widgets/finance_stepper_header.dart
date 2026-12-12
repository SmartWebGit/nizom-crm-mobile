import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// "‹ 12.12.2026 ›": the day or month a report shows, a step back and a step forward. There is no
/// step past today ([canGoForward] off).
class FinanceStepperHeader extends StatelessWidget {
  const FinanceStepperHeader({
    super.key,
    required this.label,
    required this.onBack,
    required this.onForward,
    required this.canGoForward,
  });

  final String label;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final bool canGoForward;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        AppIconButton(
          icon: LucideIcons.chevronLeft,
          tooltip: l10n.periodBack,
          onPressed: onBack,
        ),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppIconButton(
          icon: LucideIcons.chevronRight,
          tooltip: l10n.periodForward,
          onPressed: canGoForward ? onForward : null,
        ),
      ],
    );
  }
}
