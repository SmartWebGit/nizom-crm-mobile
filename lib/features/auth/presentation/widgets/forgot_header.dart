import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_slide_switcher.dart';

/// "Password recovery" (26/800) over "Step 2 of 3", at the top of the forgot-password screen, like
/// the titles of the other screens of the app.
class ForgotHeader extends StatelessWidget {
  const ForgotHeader({super.key, required this.step, required this.total});

  /// From 1.
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.forgotTitle, style: theme.textTheme.titleLarge),
          ),
          AppSlideSwitcher<int>(
            value: step,
            axis: Axis.vertical,
            shift: 0.5,
            clip: true,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.forgotStepOf(step, total),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
