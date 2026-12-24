import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/sheet_history_button.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_link_tile.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_image.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The details of one line about money, the same for a wallet operation, an income or expense, a
/// finding of the cash control and a forgiven debt: the sum, the facts line by line, whose it is
/// (rows that open the cards), the receipt as printed, and at the bottom what can be done.
class MoneyDetailsSheet extends ConsumerWidget {
  const MoneyDetailsSheet({
    super.key,
    required this.title,
    this.subtitle,
    this.amount,
    this.cancelled = false,
    this.signed = true,
    this.facts = const [],
    this.links = const [],
    this.more = const [],
    this.receiptCode,
    this.actions = const [],
    this.hasHistory = false,
  });

  final String title;
  final String? subtitle;

  /// The sum on top; `null`: the line has no single one. See [CashFlowAmount] for [cancelled] and
  /// [signed].
  final num? amount;
  final bool cancelled;
  final bool signed;

  /// How, by whom, why: one line each, the empty ones are left out.
  final List<String> facts;

  final List<MoneyLink> links;

  /// What else the line has (the charges of a month), under the [links].
  final List<Widget> more;

  /// The operation's own receipt, shown at once and with "Share".
  final String? receiptCode;

  /// The buttons of the line, under "Share".
  final List<Widget> actions;

  /// The line is a record with a history: opened with `showSheetWithHistory`, it gets the button
  /// for those who may read it.
  final bool hasHistory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final amount = this.amount;
    final code = receiptCode;
    final buttons = [
      if (code != null) WalletReceiptShareButton(code: code),
      ...actions,
      if (hasHistory && canViewAuditHistory(ref.watch(currentRoleProvider)))
        const SheetHistoryButton(),
    ];

    return AppSheetFrame(
      title: title,
      subtitle: subtitle,
      footer: buttons.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s2,
              children: buttons,
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (amount != null)
            CashFlowAmount(
              amount: amount,
              cancelled: cancelled,
              signed: signed,
              large: true,
            ),
          for (final fact in facts)
            if (fact.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s1),
              Text(
                fact,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          for (final (index, link) in links.indexed) ...[
            SizedBox(height: index == 0 ? AppSpacing.s3 : AppSpacing.s1h),
            MoneyLinkTile(link: link),
          ],
          ...more,
          if (code != null) ...[
            const SizedBox(height: AppSpacing.s4),
            SectionDivider(label: l10n.studentOnlineReceipt),
            const SizedBox(height: AppSpacing.s2),
            WalletReceiptImage(code: code),
          ],
        ],
      ),
    );
  }
}
