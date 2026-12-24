import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_attention_block.dart';

/// "Cash control this month" on the manager's home: complaints, receipts that did not reach the
/// client, wrong charges. A row opens its tab of the cash control. Nothing to look at, or a failed
/// load, draws nothing.
class DeskCashAlerts extends ConsumerWidget {
  const DeskCashAlerts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(deskCashAlertsProvider).value;
    if (summary == null) return const SizedBox.shrink();
    return CashAttentionBlock(
      title: context.l10n.deskCashAlerts,
      summary: summary,
      onOpen: (tab) => context.push(
        Uri(
          path: AppRoutes.cashControl,
          queryParameters: {'tab': tab.name},
        ).toString(),
      ),
      onOpenComplaints: () => context.push(AppRoutes.complaints),
    );
  }
}
