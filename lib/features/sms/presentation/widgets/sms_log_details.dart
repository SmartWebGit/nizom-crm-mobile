import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_movement_row.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_timeline.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The body of the SMS sheet: why it did not go or arrive, the text and its size, the phone, the
/// event, who sent it, what it is about, what happened to it step by step and what the balance paid.
/// Of a row that is not loaded in full yet it shows what the row knows.
class SmsLogDetails extends StatelessWidget {
  const SmsLogDetails({
    super.key,
    required this.log,
    required this.onOpenOriginal,
    this.onOpenRelated,
  });

  final SmsLog log;

  /// Opens the SMS this one repeats; `null` while an action is running.
  final ValueChanged<int>? onOpenOriginal;

  /// Opens the group or the task the SMS is about; `null` when there is nothing to open.
  final VoidCallback? onOpenRelated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = log.reason(l10n);
    final delivery = log.deliveryStatus;
    final why = delivery?.why(l10n);
    final original = log.resendOfLogId;
    const gap = SizedBox(height: AppSpacing.s3);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reason != null) ...[
          SmsNote(icon: LucideIcons.info, tone: log.status.tone, text: reason),
          gap,
        ],
        if (delivery != null && why != null) ...[
          SmsNote(icon: delivery.icon, tone: delivery.tone, text: why),
          gap,
        ],
        InfoItem(label: l10n.smsLogText, value: log.text),
        const SizedBox(height: AppSpacing.s1),
        Text(
          switch (log.charCount) {
            final chars? => l10n.smsLogSize(log.parts, chars, log.chargedParts),
            null => l10n.smsLogParts(log.parts, log.chargedParts),
          },
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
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
        if (log.initiatedByName case final by?) ...[
          gap,
          InfoItem(label: l10n.smsLogInitiatedBy, value: by),
        ],
        if (log.relatedEntityName case final related?) ...[
          gap,
          if (onOpenRelated == null)
            InfoItem(label: l10n.smsLogRelated, value: related)
          else
            AppTile(
              title: related,
              subtitle: l10n.smsLogRelated,
              onTap: onOpenRelated,
            ),
        ],
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: l10n.smsLogTimeline),
        gap,
        AppTimeline(steps: _steps(l10n)),
        if (original != null) ...[
          const SizedBox(height: AppSpacing.s1),
          AppButton(
            label: l10n.smsLogOpenOriginal,
            variant: AppButtonVariant.text,
            size: AppButtonSize.medium,
            onPressed: onOpenOriginal == null
                ? null
                : () => onOpenOriginal!(original),
          ),
        ],
        if (log.movements.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.smsLogMovements),
          gap,
          for (final (index, movement) in log.movements.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            SmsMovementRow(movement: movement),
          ],
        ],
      ],
    );
  }

  /// The server's steps, or the times the row has until they come.
  List<TimelineStep> _steps(AppLocalizations l10n) {
    if (log.timeline.isNotEmpty) {
      return [
        for (final (:at, :title) in log.timeline)
          (title: title, meta: formatDateTime(at)),
      ];
    }
    return [
      (title: l10n.smsLogCreated, meta: formatDateTime(log.createdAt)),
      if (log.sentAt case final at?)
        (title: l10n.smsLogSentAt, meta: formatDateTime(at)),
      if (log.deliveredAt case final at?)
        (title: l10n.smsLogDeliveredAt, meta: formatDateTime(at)),
    ];
  }
}
