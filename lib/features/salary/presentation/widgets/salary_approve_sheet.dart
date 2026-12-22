import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_rounding_choice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// Approving a payout with dirams: round it to whole somoni (the default, branches pay no dirams)
/// or keep it exact. Asked only when the two differ.
class SalaryApproveSheet extends StatefulWidget {
  const SalaryApproveSheet({
    super.key,
    required this.netAmount,
    required this.roundedNetAmount,
    required this.title,
  });

  /// The payout as calculated.
  final num netAmount;
  final num roundedNetAmount;
  final String title;

  /// `true`: keep the exact sum; `false`: round it; `null`: closed without approving.
  static Future<bool?> show(
    BuildContext context, {
    required num netAmount,
    required num roundedNetAmount,
    required String title,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => SalaryApproveSheet(
      netAmount: netAmount,
      roundedNetAmount: roundedNetAmount,
      title: title,
    ),
  );

  @override
  State<SalaryApproveSheet> createState() => _SalaryApproveSheetState();
}

class _SalaryApproveSheetState extends State<SalaryApproveSheet> {
  bool _exact = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetFrame(
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalaryRoundingChoice(
            exact: _exact,
            onChanged: (exact) => setState(() => _exact = exact),
          ),
          const SizedBox(height: AppSpacing.s3),
          FinanceLine(
            label: l10n.payslipToPay,
            value: formatTjs(
              _exact ? widget.netAmount : widget.roundedNetAmount,
            ),
            strong: true,
          ),
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.salaryApprove,
            onPressed: () => Navigator.of(context).pop(_exact),
          ),
        ],
      ),
    );
  }
}
