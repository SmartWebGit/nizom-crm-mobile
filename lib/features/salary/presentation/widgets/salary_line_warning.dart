import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_steps.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Under a corrected line whose calculation has changed since (or is gone): what was, what is now
/// and the two answers, keep the hand-made sum or take the new one.
class SalaryLineWarning extends ConsumerStatefulWidget {
  const SalaryLineWarning({
    super.key,
    required this.line,
    required this.canDecide,
  });

  final PayrollLine line;

  /// Off in a closed month: only the words stay.
  final bool canDecide;

  @override
  ConsumerState<SalaryLineWarning> createState() => _SalaryLineWarningState();
}

class _SalaryLineWarningState extends ConsumerState<SalaryLineWarning> {
  bool _busy = false;

  Future<void> _keep() async {
    if (_busy) return;
    final actions = ref.read(salaryCorrectionActionsProvider);
    setState(() => _busy = true);
    await runSalaryStep(
      context,
      () => actions.keepLine(widget.line),
      done: context.l10n.salaryLineKept,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final line = widget.line;
    final amount = formatTjs(line.amount);
    final readOnly = ref.watch(isReadOnlyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          line.missingFromCalculation
              ? l10n.salaryLineMissing(amount)
              : l10n.salaryLineChanged(
                  formatTjs(line.calculatedAmountAtCorrection ?? 0),
                  formatTjs(line.calculatedAmount ?? 0),
                  amount,
                ),
          style: theme.textTheme.bodySmall,
        ),
        if (widget.canDecide && line.correctionId != null) ...[
          const SizedBox(height: AppSpacing.s1),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1h,
            children: [
              AppButton(
                label: l10n.salaryLineKeep,
                size: AppButtonSize.small,
                variant: AppButtonVariant.outline,
                expanded: false,
                loading: _busy,
                locked: readOnly,
                onPressed: _keep,
              ),
              AppButton(
                // A line that is gone has no new sum: taking the correction off removes it.
                label: line.missingFromCalculation
                    ? l10n.salaryAdjustmentDelete
                    : l10n.salaryLineTakeNew,
                size: AppButtonSize.small,
                expanded: false,
                locked: readOnly,
                onPressed: _busy
                    ? null
                    : () => revertSalaryLine(
                        context,
                        ref.read(salaryCorrectionActionsProvider),
                        line,
                      ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
