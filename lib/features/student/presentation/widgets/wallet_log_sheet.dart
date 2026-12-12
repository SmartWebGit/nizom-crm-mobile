import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_month.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_image.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_share_button.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_wallet_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/reverse_operation_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// Opens one wallet operation: what, when, how and by whom, and its receipt with "Share". The
/// staff pass the [studentId] whose wallet it is: they may cancel the operation from here.
Future<void> showWalletLogSheet(
  BuildContext context,
  WalletLog log, {
  int? studentId,
}) => showAppSheet<void>(
  context,
  builder: (_) => WalletLogDetails(log: log, studentId: studentId),
);

/// The body of [showWalletLogSheet]: the signed sum, the operation's facts line by line, and the
/// cash desk's receipt when the operation has one. For staff who may (`transactions:reverse`), an
/// operation not cancelled yet and not itself a cancellation has "Cancel the operation".
class WalletLogDetails extends ConsumerWidget {
  const WalletLogDetails({super.key, required this.log, this.studentId});

  final WalletLog log;
  final int? studentId;

  Future<void> _reverse(BuildContext context, WidgetRef ref, int id) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final actions = ref.read(studentWalletActionsProvider);
    final done = await ReverseOperationSheet.show(
      context,
      operation:
          '${log.operation.label(l10n) ?? log.type ?? l10n.walletOperationOther} · '
          '${formatTjs(log.amount.abs())}',
      onSubmit: ({required reason, required idempotencyKey}) => actions.reverse(
        studentId: id,
        operationId: log.id,
        reason: reason,
        idempotencyKey: idempotencyKey,
      ),
    );
    if (done && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final income = log.amount > 0;
    final sign = income ? '+' : (log.amount < 0 ? '−' : '');
    final method = log.paymentMethod?.label(l10n);
    final cashier = log.cashierName;
    final reason = log.reversalReason;
    final code = log.receiptCode;
    final staffStudent = studentId;
    // The student whose operation the staff may cancel here; `null`: no cancel button.
    final id =
        staffStudent != null &&
            !log.isReversed &&
            log.operation != WalletOperation.reversal &&
            can(ref.watch(currentRoleProvider), AppAction.transactionsReverse)
        ? staffStudent
        : null;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final facts = [
      ?walletLogMonthLine(l10n, log),
      ?method,
      if (cashier != null) l10n.walletCashier(cashier),
      if (log.isReversed)
        reason == null
            ? l10n.walletReversed
            : l10n.walletReversedBecause(reason)
      else if (log.operation == WalletOperation.reversal)
        ?reason,
    ];

    return AppSheetFrame(
      title: log.operation.label(l10n) ?? log.type ?? l10n.walletOperationOther,
      subtitle: formatDateTime(log.createdAt),
      footer: id == null && code == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (code != null) WalletReceiptShareButton(code: code),
                if (code != null && id != null)
                  const SizedBox(height: AppSpacing.s2),
                if (id != null)
                  AppButton(
                    label: l10n.reverseTitle,
                    icon: LucideIcons.undo2,
                    variant: AppButtonVariant.dangerOutline,
                    locked: ref.watch(isReadOnlyProvider),
                    onPressed: () => _reverse(context, ref, id),
                  ),
              ],
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$sign${formatTjs(log.amount.abs())}',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: log.isReversed
                  ? theme.colorScheme.onSurfaceVariant
                  : (income ? colors.soft(AppTone.success).foreground : null),
              decoration: log.isReversed ? TextDecoration.lineThrough : null,
            ),
          ),
          for (final fact in facts) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(fact, style: muted),
          ],
          if (code != null) ...[
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.studentOnlineReceipt),
            WalletReceiptImage(code: code),
          ],
        ],
      ),
    );
  }
}
