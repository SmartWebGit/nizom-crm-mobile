import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/data/payslip_pdf.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/payslip_hero_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/payslip_line_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:printing/printing.dart';

/// The mentor's payslip of one month (DESIGN.md, "Расчётный листок"): back, the month, "Payslip ·
/// center", the status; a blue card with what is to be paid; accrued and deducted lines; and
/// "Download PDF" pinned at the bottom (the PDF is built in the phone and shared).
class PayslipScreen extends ConsumerStatefulWidget {
  const PayslipScreen({super.key, required this.recordId});

  final int recordId;

  @override
  ConsumerState<PayslipScreen> createState() => _PayslipScreenState();
}

class _PayslipScreenState extends ConsumerState<PayslipScreen> {
  bool _sharing = false;

  Future<void> _sharePdf(Payslip payslip) async {
    final l10n = context.l10n;
    // Read before the awaits: the toast still shows if the screen is closed meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final bytes = await PayslipPdf.build(payslip, l10n);
      await Printing.sharePdf(
        bytes: Uint8List.fromList(bytes),
        filename: PayslipPdf.fileName(payslip),
      );
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(mentorPayslipProvider(widget.recordId));
    final payslip = async.valueOrNull;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: async.when(
          skipLoadingOnRefresh: true,
          loading: () => ListView(
            padding: context.screenPadding,
            children: const [SkeletonTileList(itemCount: 5, avatar: false)],
          ),
          error: (error, _) => ErrorState(
            message: errorMessage(l10n, error),
            onRetry: () =>
                ref.invalidate(mentorPayslipProvider(widget.recordId)),
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () =>
                ref.refresh(mentorPayslipProvider(widget.recordId).future),
            child: _Body(payslip: data),
          ),
        ),
      ),
      bottomNavigationBar: payslip == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  AppSpacing.s2,
                  AppSpacing.screenH,
                  AppSpacing.s3,
                ),
                child: AppButton(
                  label: l10n.payslipDownloadPdf,
                  icon: Icons.download_rounded,
                  variant: AppButtonVariant.outline,
                  loading: _sharing,
                  onPressed: () => _sharePdf(payslip),
                ),
              ),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.payslip});

  final Payslip payslip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final subtitle = [l10n.payslipTitle, ?payslip.centerName].join(' · ');

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: context.screenPadding,
      children: [
        Row(
          children: [
            AppIconButton(
              icon: Icons.chevron_left_rounded,
              tooltip: l10n.actionBack,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatMonthYear(l10n, payslip.month, payslip.year),
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: payslip.status.payrollLabel(l10n),
              tone: payslip.status.payrollTone,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s3),
        PayslipHeroCard(payslip: payslip),
        if (payslip.plannedWorkDays > 0) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.payslipWorkedDays(payslip.workedDays, payslip.plannedWorkDays),
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(
          label: '${l10n.payslipAccrued} · ${formatTjs(payslip.accrualsTotal)}',
        ),
        const SizedBox(height: AppSpacing.s2),
        for (final line in payslip.accruals) ...[
          PayslipLineTile(line: line, deduction: false),
          const SizedBox(height: AppSpacing.s1h),
        ],
        if (payslip.deductions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s3),
          SectionDivider(
            label:
                '${l10n.payslipDeducted} · ${formatTjs(payslip.deductionsTotal)}',
          ),
          const SizedBox(height: AppSpacing.s2),
          for (final line in payslip.deductions) ...[
            PayslipLineTile(line: line, deduction: true),
            const SizedBox(height: AppSpacing.s1h),
          ],
        ],
      ],
    );
  }
}
