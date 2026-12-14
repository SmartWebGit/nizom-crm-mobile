import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/providers/payroll_contracts_providers.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contract_sheet.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contract_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Payroll contract" on a teacher's or an employee's card: the versions, the newest first, and a
/// button for a new one. For those who may set pay (SuperAdmin, Manager); nobody else sees it.
class PayrollContractsSection extends ConsumerWidget {
  const PayrollContractsSection({super.key, required this.subject});

  final PayrollSubject subject;

  /// Whether the signed-in person sets pay.
  static bool visibleFor(WidgetRef ref) =>
      can(ref.watch(currentRoleProvider), AppAction.employeesContract);

  void _open(BuildContext context, WidgetRef ref, PayrollContract? contract) {
    final l10n = context.l10n;
    if (ref.read(isReadOnlyProvider)) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    if (contract != null && contract.isLocked) {
      ScaffoldMessenger.of(context).showInfo(l10n.payrollLockedHint);
      return;
    }
    PayrollContractSheet.show(context, subject: subject, contract: contract);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final contracts = ref.watch(payrollContractsProvider(subject));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.payrollSectionTitle),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock<List<PayrollContract>>(
          value: contracts,
          loading: const SkeletonTileList(itemCount: 1, avatar: false),
          onRetry: () => ref.invalidate(payrollContractsProvider(subject)),
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                  child: Text(
                    l10n.payrollEmpty,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final contract in items) ...[
                PayrollContractTile(
                  contract: contract,
                  onTap: () => _open(context, ref, contract),
                ),
                const SizedBox(height: AppSpacing.s2),
              ],
            ],
          ),
        ),
        AppButton(
          label: l10n.payrollAdd,
          icon: LucideIcons.plus,
          variant: AppButtonVariant.outline,
          onPressed: () => _open(context, ref, null),
        ),
      ],
    );
  }
}
