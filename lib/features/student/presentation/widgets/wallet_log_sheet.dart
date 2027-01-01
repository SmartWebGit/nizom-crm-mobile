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
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/show_sheet_with_history.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_month.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_wallet_actions.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/reverse_operation_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Opens one wallet operation: what, when, how and by whom, and its receipt with "Share". The
/// staff pass the [studentId] whose wallet it is: they may cancel the operation from here and read
/// its history.
Future<void> showWalletLogSheet(
  BuildContext context,
  WalletLog log, {
  int? studentId,
}) => showSheetWithHistory(
  context,
  record: studentId == null
      ? null
      : (entityType: 'AccountLog', entityId: log.id),
  title: _operationTitle(context.l10n, log),
  builder: (_) => WalletLogDetails(log: log, studentId: studentId),
);

String _operationTitle(AppLocalizations l10n, WalletLog log) =>
    log.operation.label(l10n) ?? log.type ?? l10n.walletOperationOther;

/// The body of [showWalletLogSheet]: the signed sum, the operation's facts line by line, and the
/// cash desk's receipt when the operation has one. For staff who may (`transactions:reverse`), an
/// operation not cancelled yet and not itself a cancellation has "Cancel the operation".
class WalletLogDetails extends ConsumerWidget {
  const WalletLogDetails({super.key, required this.log, this.studentId});

  final WalletLog log;
  final int? studentId;

  Future<void> _reverse(BuildContext context, WidgetRef ref, int id) async {
    final navigator = Navigator.of(context);
    final actions = ref.read(studentWalletActionsProvider);
    final done = await ReverseOperationSheet.show(
      context,
      operation:
          '${_operationTitle(context.l10n, log)} · '
          '${formatTjs(log.amount.abs())}',
      isCharge: log.operation == WalletOperation.monthlyCharge,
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
    final cashier = log.cashierName;
    final reason = log.reversalReason;
    final staffStudent = studentId;
    // The student whose operation the staff may cancel here; `null`: no cancel button.
    final id =
        staffStudent != null &&
            !log.isReversed &&
            log.operation.canBeReversed &&
            can(ref.watch(currentRoleProvider), AppAction.transactionsReverse)
        ? staffStudent
        : null;

    return MoneyDetailsSheet(
      title: _operationTitle(l10n, log),
      subtitle: formatDateTime(log.createdAt),
      amount: log.amount,
      cancelled: log.isReversed,
      facts: [
        ?walletLogMonthLine(l10n, log),
        ?log.paymentMethod?.label(l10n),
        if (cashier != null) l10n.walletCashier(cashier),
        if (log.isReversed)
          reason == null
              ? l10n.walletReversed
              : l10n.walletReversedBecause(reason)
        else if (log.operation == WalletOperation.reversal)
          ?reason,
      ],
      receiptCode: log.receiptCode,
      actions: [
        if (id != null)
          AppButton(
            label: l10n.reverseTitle,
            icon: LucideIcons.undo2,
            variant: AppButtonVariant.dangerOutline,
            locked: ref.watch(isReadOnlyProvider),
            onPressed: () => _reverse(context, ref, id),
          ),
      ],
      hasHistory: staffStudent != null,
    );
  }
}
