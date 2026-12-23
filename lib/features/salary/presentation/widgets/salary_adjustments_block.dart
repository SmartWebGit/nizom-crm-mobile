import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_target.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// What was added to a record by hand, and the button that adds more. A closed month takes no more
/// of it: the button then puts the line into the next month, marked as this one's correction.
class SalaryAdjustmentsBlock extends ConsumerWidget {
  const SalaryAdjustmentsBlock({super.key, required this.record});

  final PayrollRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = record.ownAdjustments;
    final canAdd = can(
      ref.watch(currentRoleProvider),
      AppAction.financeSalaryAdjust,
    );
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.salaryAdjustmentsTitle),
        gap,
        if (items.isEmpty) AppFormHint(l10n.salaryAdjustmentsEmpty),
        for (final (index, adjustment) in items.indexed) ...[
          if (index > 0) gap,
          SalaryAdjustmentTile(adjustment: adjustment),
        ],
        if (canAdd) ...[
          const SizedBox(height: AppSpacing.s3),
          AppButton(
            label: record.isLocked
                ? l10n.salaryAdjustmentAddNext
                : l10n.salaryAdjustmentSubmit,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            icon: LucideIcons.plus,
            locked: ref.watch(isReadOnlyProvider),
            onPressed: () => SalaryAdjustmentSheet.add(
              context,
              target: PayrollTarget.ofRecord(record),
              isDraft: record.status == PayrollStatus.draft,
            ),
          ),
        ],
      ],
    );
  }
}
