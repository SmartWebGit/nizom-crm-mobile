import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/domain/quick_action.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/run_quick_action.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/quick_action_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The staff's quick actions at the top of the home, after the web's desks (`home/configs/desk.ts`):
/// what each role does many times a day, one press away. For the front desk (Admin) that is first of
/// all taking money, so it is the one big button; the keys under it are the rest.
class DeskQuickActions extends ConsumerWidget {
  const DeskQuickActions({super.key, required this.role});

  final Role role;

  static const _frontDesk = [
    QuickAction.createStudent,
    QuickAction.createCandidate,
    QuickAction.debtors,
    QuickAction.cashFlow,
    QuickAction.schedule,
    QuickAction.sms,
  ];

  static const _head = [
    QuickAction.createStudent,
    QuickAction.createGroup,
    QuickAction.cashFlow,
    QuickAction.cashControl,
    QuickAction.schedule,
    QuickAction.reports,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final readOnly = ref.watch(isReadOnlyProvider);
    final frontDesk = role == Role.admin;
    const main = QuickAction.acceptPayment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (frontDesk && main.allowed(role)) ...[
          AppButton(
            label: main.label(l10n),
            icon: main.icon,
            locked: readOnly,
            onPressed: () => runQuickAction(context, main),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
        QuickActionGrid(
          actions: [
            for (final action in frontDesk ? _frontDesk : _head)
              if (action.allowed(role)) action,
          ],
        ),
      ],
    );
  }
}
