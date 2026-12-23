import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_rounding_choice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// Approving a month with something to decide or to know: a payout with dirams is rounded to whole
/// somoni (the default, branches pay no dirams) or kept exact, and lessons nobody marked as held
/// stay unpaid once the month is closed.
class SalaryApproveSheet extends StatefulWidget {
  const SalaryApproveSheet({
    super.key,
    required this.netAmount,
    required this.roundedNetAmount,
    required this.unconfirmedLessons,
  });

  /// The payout as calculated.
  final num netAmount;

  /// `null` from an older server: there is nothing to choose then.
  final num? roundedNetAmount;
  final int unconfirmedLessons;

  /// `true`: keep the exact sum; `false`: round it; `null`: closed without approving. A whole sum
  /// with nothing left unmarked needs no question and answers `false` at once.
  static Future<bool?> ask(
    BuildContext context, {
    required num netAmount,
    required num? roundedNetAmount,
    required int unconfirmedLessons,
  }) async =>
      unconfirmedLessons == 0 &&
          !RoundedPayoutNote.differs(netAmount, roundedNetAmount)
      ? false
      : await showAppSheet<bool>(
          context,
          builder: (_) => SalaryApproveSheet(
            netAmount: netAmount,
            roundedNetAmount: roundedNetAmount,
            unconfirmedLessons: unconfirmedLessons,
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
    final rounded = widget.roundedNetAmount;
    final lessons = widget.unconfirmedLessons;
    return AppSheetFrame(
      title: l10n.salaryApprove,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lessons > 0) ...[
            AppNotice(
              title: l10n.salaryIssueLessons(lessons),
              message: l10n.salaryApproveLessonsHint,
              icon: LucideIcons.triangleAlert,
              tone: AppTone.warning,
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
          if (RoundedPayoutNote.differs(widget.netAmount, rounded)) ...[
            SalaryRoundingChoice(
              exact: _exact,
              onChanged: (exact) => setState(() => _exact = exact),
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
          FinanceLine(
            label: l10n.payslipToPay,
            value: formatTjs(
              _exact ? widget.netAmount : rounded ?? widget.netAmount,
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
