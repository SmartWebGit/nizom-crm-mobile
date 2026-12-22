import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

/// One SMS in full: why it did not go or arrive, the text, the times, who sent it; "Send again"
/// when the server allows it and the student's card when there is one ([studentLink] is off where
/// the sheet is opened from that card).
class SmsLogSheet extends ConsumerStatefulWidget {
  const SmsLogSheet({super.key, required this.log, this.studentLink = true});

  final SmsLog log;
  final bool studentLink;

  static Future<void> show(
    BuildContext context,
    SmsLog log, {
    bool studentLink = true,
  }) => showAppSheet<void>(
    context,
    builder: (_) => SmsLogSheet(log: log, studentLink: studentLink),
  );

  @override
  ConsumerState<SmsLogSheet> createState() => _SmsLogSheetState();
}

class _SmsLogSheetState extends ConsumerState<SmsLogSheet> {
  bool _busy = false;

  Future<void> _resend() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final log = widget.log;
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
      navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.smsResendError),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final log = widget.log;
    final reason = log.reason(l10n);
    final why = log.deliveryStatus?.why(l10n);
    final studentId = widget.studentLink ? log.studentId : null;
    final related = log.relatedEntityName;
    final by = log.initiatedByName;
    const gap = SizedBox(height: AppSpacing.s3);
    return AppSheetFrame(
      title: log.recipient(l10n),
      subtitle: log.status.label(l10n),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (log.canResend)
            AppButton(
              label: l10n.smsResend,
              icon: LucideIcons.send,
              loading: _busy,
              locked: ref.watch(isReadOnlyProvider),
              onPressed: _busy ? null : _resend,
            ),
          if (log.canResend && studentId != null)
            const SizedBox(height: AppSpacing.s2),
          if (studentId != null)
            AppButton(
              label: l10n.cashOpenStudent,
              variant: AppButtonVariant.outline,
              onPressed: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.studentCard(studentId));
              },
            ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reason != null) ...[
            SmsNote(
              icon: LucideIcons.info,
              tone: log.status.tone,
              text: reason,
            ),
            gap,
          ],
          if (why != null) ...[
            SmsNote(
              icon: log.deliveryStatus!.icon,
              tone: log.deliveryStatus!.tone,
              text: why,
            ),
            gap,
          ],
          InfoItem(label: l10n.smsLogText, value: log.text),
          gap,
          InfoItem(
            label: l10n.smsLogPhone,
            value: log.phoneNumber.isEmpty
                ? l10n.smsLogNoPhone
                : formatPhone(log.phoneNumber),
          ),
          gap,
          InfoItem(
            label: l10n.smsLogEvent,
            value: [
              ?log.event?.label(l10n),
              ?log.source?.label(l10n),
            ].join(' · '),
          ),
          if (related != null) ...[
            gap,
            InfoItem(label: l10n.smsLogRelated, value: related),
          ],
          gap,
          InfoItem(
            label: l10n.smsLogCreated,
            value: formatDateTime(log.createdAt),
          ),
          if (log.sentAt != null) ...[
            gap,
            InfoItem(
              label: l10n.smsLogSentAt,
              value: formatDateTime(log.sentAt),
            ),
          ],
          if (log.deliveredAt != null) ...[
            gap,
            InfoItem(
              label: l10n.smsLogDeliveredAt,
              value: formatDateTime(log.deliveredAt),
            ),
          ],
          gap,
          Text(
            [
              l10n.smsLogParts(log.parts, log.chargedParts),
              if (by != null) '${l10n.smsLogInitiatedBy}: $by',
              if (log.isResend) l10n.smsLogResendOf,
            ].join('\n'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
