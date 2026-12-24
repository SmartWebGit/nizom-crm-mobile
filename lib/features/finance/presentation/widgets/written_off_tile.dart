import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The debts forgiven in the days of a money screen (the web's `WrittenOffDebtsSummary`): a quiet
/// row beside its sums, because it is not money and is in none of them. Opens the journal of the
/// same days, [from] and [to] included.
class WrittenOffTile extends StatelessWidget {
  const WrittenOffTile({
    super.key,
    required this.from,
    required this.to,
    this.amount,
    this.count,
  });

  final DateTime from;
  final DateTime to;

  /// `null`: only the [count] is known.
  final num? amount;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.neutral);
    final amount = this.amount;
    final count = this.count;
    return AppTile(
      title: [l10n.writtenOffTitle, if (count != null) '$count'].join(' · '),
      titleMaxLines: 2,
      subtitle: l10n.writtenOffHint,
      leading: AppIconSquare(
        icon: LucideIcons.badgeMinus,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: amount == null
          ? null
          : Text(
              formatTjs(amount),
              maxLines: 1,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
      showChevron: true,
      onTap: () => context.push(AppRoutes.debtWriteOffsOf(from: from, to: to)),
    );
  }
}
