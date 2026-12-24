import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// What can be done with all the debtors at once: an SMS to everybody and the Excel file. The
/// SMS goes to the debtors of this month (the server picks them itself), so another month on the
/// screen, or a month without debts, has no such button. With neither, nothing is drawn.
class DebtorsActions extends ConsumerWidget {
  const DebtorsActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    // A SuperAdmin's file is of one branch (`centerId` is required): no button on "all branches".
    final canExport =
        can(role, AppAction.debtsExport) &&
        !(role == Role.superAdmin && ref.watch(centerIdFilterProvider) == null);
    final month = ref.watch(debtorsMonthProvider);
    final now = dushanbeNow();
    final canWrite =
        can(role, AppAction.settingsSmsLogsView) &&
        ref.watch(effectiveCenterIdProvider) != null &&
        month.year == now.year &&
        month.month == now.month &&
        (ref.watch(debtorsSummaryProvider)?.uniqueDebtors ?? 0) > 0;
    if (!canExport && !canWrite) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.s2,
        AppSpacing.screenH,
        0,
      ),
      child: Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        children: [
          if (canWrite)
            AppButton(
              label: context.l10n.debtorsWriteSms,
              icon: LucideIcons.send,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.small,
              expanded: false,
              locked: ref.watch(isReadOnlyProvider),
              onPressed: () =>
                  context.push(AppRoutes.smsNew, extra: smsToDebtors),
            ),
          if (canExport)
            ExcelShareButton(load: ref.read(exportDebtorsProvider)),
        ],
      ),
    );
  }
}
