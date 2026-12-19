import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One payment SMS the client did not get: to whom, what it was about and why it did not arrive.
class CashSmsProblemRow extends StatelessWidget {
  const CashSmsProblemRow({super.key, required this.problem, this.onTap});

  final SmsProblem problem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.warning);
    return AppTile(
      title: problem.recipientName ?? formatPhone(problem.phoneNumber),
      subtitle: [
        [
          ?problem.eventType?.label(l10n),
          formatDateTime(problem.createdAt),
        ].join(' · '),
        if (problem.recipientName != null && problem.phoneNumber != null)
          formatPhone(problem.phoneNumber),
        problem.reason.label(l10n),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 3,
      state: TileState.attention,
      leading: AppIconSquare(
        icon: LucideIcons.messageSquareOff,
        background: tone.background,
        foreground: tone.foreground,
      ),
      onTap: onTap,
    );
  }
}
