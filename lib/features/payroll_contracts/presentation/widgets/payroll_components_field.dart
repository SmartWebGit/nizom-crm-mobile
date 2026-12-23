import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// What the contract pays for: a row per kind of pay, a tap turns it on and opens its rate field;
/// a salary also asks whether it is paid in full or by the days worked.
///
/// The widget holds no state: the sheet keeps [selected], [rates] and [byWorkedDays].
class PayrollComponentsField extends StatelessWidget {
  const PayrollComponentsField({
    super.key,
    required this.kinds,
    required this.selected,
    required this.rates,
    required this.byWorkedDays,
    required this.onToggle,
    required this.onModeChanged,
    required this.onEdited,
    this.enabled = true,
  });

  final List<PayrollComponentKind> kinds;
  final Set<PayrollComponentKind> selected;
  final Map<PayrollComponentKind, TextEditingController> rates;
  final bool byWorkedDays;
  final ValueChanged<PayrollComponentKind> onToggle;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onEdited;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final kind in kinds) ...[
          AppTile(
            title: kind.label(l10n),
            subtitle: kind.unit(l10n),
            state: selected.contains(kind)
                ? TileState.selected
                : TileState.normal,
            onTap: enabled ? () => onToggle(kind) : null,
            showChevron: false,
          ),
          if (selected.contains(kind)) ...[
            const SizedBox(height: AppSpacing.s2),
            AppTextField(
              controller: rates[kind]!,
              label: l10n.payrollRate(kind.label(l10n)),
              hint: kind.isPercent ? '10' : '2000',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [const AmountInputFormatter()],
              enabled: enabled,
              onChanged: (_) => onEdited(),
              validator: (value) =>
                  PayrollContractRules.validRate(kind, value ?? '')
                  ? null
                  : kind.isPercent
                  ? l10n.payrollPercentInvalid
                  : l10n.payrollRateInvalid,
            ),
            if (kind.hasWorkedDaysMode) ...[
              const SizedBox(height: AppSpacing.s2),
              AppSegmented<bool>(
                segments: [
                  AppSegment(value: false, label: l10n.payrollFixedFull),
                  AppSegment(value: true, label: l10n.payrollFixedByDays),
                ],
                selected: byWorkedDays,
                onChanged: enabled ? onModeChanged : (_) {},
              ),
              const SizedBox(height: AppSpacing.s1),
              AppFormHint(
                byWorkedDays
                    ? l10n.payrollFixedByDaysHint
                    : l10n.payrollFixedFullHint,
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.s2),
        ],
      ],
    );
  }
}
