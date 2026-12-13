import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';

/// A signed sum of money: `+1 200 TJS` green for money in, `−300 TJS` for money out, struck
/// through and grey when the operation was cancelled.
class CashFlowAmount extends StatelessWidget {
  const CashFlowAmount({
    super.key,
    required this.amount,
    this.cancelled = false,
    this.large = false,
  });

  final num amount;
  final bool cancelled;

  /// The headline of a details sheet instead of a row's end.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final sign = amount > 0 ? '+' : (amount < 0 ? '−' : '');
    final base = large
        ? theme.textTheme.headlineSmall
        : theme.textTheme.titleSmall;
    return Text(
      '$sign${formatTjs(amount.abs())}',
      maxLines: 1,
      style: base?.copyWith(
        fontWeight: FontWeight.w800,
        color: cancelled
            ? theme.colorScheme.onSurfaceVariant
            : (amount > 0 ? colors.successText : null),
        decoration: cancelled ? TextDecoration.lineThrough : null,
      ),
    );
  }
}
