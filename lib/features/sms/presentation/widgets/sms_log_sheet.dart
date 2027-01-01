import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_related_location.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_details.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// One SMS in full ([SmsLogDetails]); "Send again" when the server allows it and the student's card
/// when there is one ([studentLink] is off where the sheet is opened from that card).
///
/// Opened from a row it shows the row at once and the rest when it comes; by the id alone (a
/// movement of the balance) it waits for the server.
class SmsLogSheet extends ConsumerStatefulWidget {
  const SmsLogSheet({
    super.key,
    required this.id,
    this.row,
    this.studentLink = true,
  });

  final int id;
  final SmsLog? row;
  final bool studentLink;

  static Future<void> show(
    BuildContext context,
    SmsLog log, {
    bool studentLink = true,
  }) => showAppSheet<void>(
    context,
    guarded: true,
    builder: (_) => SmsLogSheet(id: log.id, row: log, studentLink: studentLink),
  );

  static Future<void> showById(BuildContext context, int id) =>
      showAppSheet<void>(
        context,
        guarded: true,
        builder: (_) => SmsLogSheet(id: id),
      );

  @override
  ConsumerState<SmsLogSheet> createState() => _SmsLogSheetState();
}

class _SmsLogSheetState extends ConsumerState<SmsLogSheet> {
  /// Changes when the person opens the SMS this one repeats.
  late int _id = widget.id;
  bool _busy = false;

  Future<void> _resend(SmsLog log) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sure = await showConfirmDialog(
      context,
      title: l10n.smsResendTitle,
      message: l10n.smsResendMessage(log.parts < 1 ? 1 : log.parts),
      confirmLabel: l10n.smsResend,
      tone: AppTone.warning,
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(smsActionsProvider).resend(log.id);
      messenger.showSuccess(l10n.smsResendDone);
      if (mounted) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.smsResendError),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  void _leaveTo(String location) {
    Navigator.of(context).pop();
    context.push(location);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = ref.watch(smsLogDetailsProvider(_id));
    final log = details.value ?? (_id == widget.id ? widget.row : null);
    final failed = details.hasError && !details.isLoading;
    final studentId = widget.studentLink ? log?.studentId : null;
    final related = log == null
        ? null
        : smsRelatedLocation(log, ref.watch(currentRoleProvider));
    final canResend = log != null && log.canResend;
    return PopScope(
      canPop: !_busy,
      child: AppSheetFrame(
        title: log?.recipient(l10n) ?? l10n.cashTabSms,
        subtitle: log?.status.label(l10n),
        footer: canResend || studentId != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canResend)
                    AppButton(
                      label: l10n.smsResend,
                      icon: LucideIcons.send,
                      loading: _busy,
                      locked: ref.watch(isReadOnlyProvider),
                      onPressed: _busy ? null : () => _resend(log),
                    ),
                  if (canResend && studentId != null)
                    const SizedBox(height: AppSpacing.s2),
                  if (studentId != null)
                    AppButton(
                      label: l10n.cashOpenStudent,
                      variant: AppButtonVariant.outline,
                      onPressed: _busy
                          ? null
                          : () => _leaveTo(AppRoutes.studentCard(studentId)),
                    ),
                ],
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (log != null)
              SmsLogDetails(
                log: log,
                onOpenOriginal: _busy ? null : (id) => setState(() => _id = id),
                onOpenRelated: _busy || related == null
                    ? null
                    : () => _leaveTo(related),
              )
            else if (!failed)
              const SkeletonBox(height: 160),
            if (failed) ...[
              if (log != null) const SizedBox(height: AppSpacing.s3),
              BlockErrorCard(
                message: l10n.smsLogLoadError,
                onRetry: () => ref.invalidate(smsLogDetailsProvider(_id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
