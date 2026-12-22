import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';

/// "Rounded: 3 400 TJS" under a payout that has dirams; nothing when there is nothing to round or
/// the server does not say.
class RoundedPayoutNote extends StatelessWidget {
  const RoundedPayoutNote({
    super.key,
    required this.netAmount,
    required this.roundedNetAmount,
    this.color,
  });

  final num netAmount;
  final num? roundedNetAmount;

  /// On a colored face; `null` is the muted text color.
  final Color? color;

  /// The payout would change when approved rounded.
  static bool differs(num netAmount, num? roundedNetAmount) =>
      roundedNetAmount != null && roundedNetAmount != netAmount;

  @override
  Widget build(BuildContext context) {
    if (!differs(netAmount, roundedNetAmount)) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Text(
      context.l10n.salaryRoundedPayout(formatTjs(roundedNetAmount!)),
      style: theme.textTheme.bodySmall?.copyWith(
        color: color ?? theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
