import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/payslip_pdf_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/payslip_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:share_plus/share_plus.dart';

/// The mentor's payslip of one month (DESIGN.md, "Расчётный листок"): back, the month, "Payslip ·
/// center", the status; a blue card with what is to be paid; accrued and deducted lines; and
/// "Download PDF" pinned at the bottom (the server builds the PDF; the phone shares it).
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
      final bytes = await ref.read(payslipPdfLoaderProvider)(payslip.recordId);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
          fileNameOverrides: [payslip.pdfFileName],
        ),
      );
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Widget _back(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: AppIconButton(
      icon: LucideIcons.chevronLeft,
      tooltip: context.l10n.actionBack,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(mentorPayslipProvider(widget.recordId));
    final payslip = async.value;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: async.when(
          skipLoadingOnRefresh: true,
          loading: () => ListView(
            padding: context.screenPadding,
            children: [
              _back(context),
              const SizedBox(height: AppSpacing.s3),
              const SkeletonTileList(itemCount: 5, avatar: false),
            ],
          ),
          // The header with "back" lives in the loaded body, so the other states need their own.
          error: (error, _) => Column(
            children: [
              Padding(padding: context.screenPadding, child: _back(context)),
              Expanded(
                child: ErrorState(
                  message: errorMessage(l10n, error),
                  onRetry: () =>
                      ref.invalidate(mentorPayslipProvider(widget.recordId)),
                ),
              ),
            ],
          ),
          data: (data) => AppRefresh(
            onRefresh: () =>
                ref.refresh(mentorPayslipProvider(widget.recordId).future),
            child: PayslipBody(payslip: data),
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
                  icon: LucideIcons.download,
                  variant: AppButtonVariant.outline,
                  loading: _sharing,
                  onPressed: () => _sharePdf(payslip),
                ),
              ),
            ),
    );
  }
}
