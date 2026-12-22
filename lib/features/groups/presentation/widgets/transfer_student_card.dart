import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_warning.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// One student of a transfer: what stays with the old group, what goes back to the wallet, what
/// the new group charges and whether the wallet covers it. A student the server will not move is
/// shown with the reason.
class TransferStudentCard extends StatelessWidget {
  const TransferStudentCard({super.key, required this.student});

  final TransferStudent student;

  Widget _money(BuildContext context, String label, num sum, {Color? color}) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: text.bodySmall)),
          const SizedBox(width: AppSpacing.s2),
          Text(formatTjs(sum), style: text.labelLarge?.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _note(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s1h),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: context.appColors.warningText),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final source = student.source;
    final target = student.target;
    final wallet = student.wallet;
    final shortfall = wallet?.shortfall ?? 0;
    final passed = source?.lessonsPassed;
    final total = source?.lessonsTotal;
    final left = target?.lessonsLeft;
    final targetTotal = target?.lessonsTotal;
    String labelled(String label, String? detail) =>
        detail == null ? label : '$label · $detail';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(student.studentName, style: theme.textTheme.titleSmall),
          if (!student.canTransfer)
            Text(
              l10n.transferCannot,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (student.canTransfer &&
              source != null &&
              target != null &&
              wallet != null) ...[
            _money(
              context,
              labelled(
                l10n.transferKept,
                passed != null && total != null && total > 0
                    ? l10n.transferLessonsPassed(passed, total)
                    : null,
              ),
              source.keptAmount,
            ),
            if (source.debtAmount > 0)
              _money(
                context,
                l10n.transferDebt,
                source.debtAmount,
                color: theme.colorScheme.error,
              ),
            _money(context, l10n.transferMoved, source.movedAmount),
            _money(
              context,
              labelled(
                l10n.transferCharge,
                left != null && targetTotal != null
                    ? l10n.groupFirstPeriodLessonsCount(left, targetTotal)
                    : null,
              ),
              target.amount,
            ),
            _money(context, l10n.transferWalletAfter, wallet.balanceAfter),
          ],
          if (shortfall > 0)
            _note(context, l10n.transferShortfall(formatTjs(shortfall))),
          for (final code in student.warnings)
            // The shortfall line already says the wallet is short.
            if (code != 'INSUFFICIENT_BALANCE' || shortfall <= 0)
              if (transferWarningText(l10n, code) case final text?)
                _note(context, text),
        ],
      ),
    );
  }
}
