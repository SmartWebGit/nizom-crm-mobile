import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_segments.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_templates_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_placeholder_keys.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_test_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The text of one automatic SMS in the language on screen: labels to insert, the SMS count,
/// "Back to standard" and a test SMS. A cash-desk SMS cannot be saved without the receipt link.
class SmsTemplateSheet extends ConsumerStatefulWidget {
  const SmsTemplateSheet({
    super.key,
    required this.template,
    required this.placeholders,
  });

  final SmsTemplate template;
  final List<String> placeholders;

  static Future<void> show(
    BuildContext context,
    SmsTemplate template,
    List<String> placeholders,
  ) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) =>
        SmsTemplateSheet(template: template, placeholders: placeholders),
  );

  @override
  ConsumerState<SmsTemplateSheet> createState() => _SmsTemplateSheetState();
}

class _SmsTemplateSheetState extends ConsumerState<SmsTemplateSheet>
    with SheetSubmit<SmsTemplateSheet> {
  late final _body = TextEditingController(text: widget.template.body);
  bool _resetting = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  bool get _missingLink =>
      widget.template.event.isCashDesk &&
      !_body.text.contains(smsReceiptLinkPlaceholder);

  bool get _canSave =>
      _body.text.trim().isNotEmpty &&
      _body.text != widget.template.body &&
      !_missingLink;

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      await ref
          .read(smsTemplateActionsProvider)
          .save(widget.template.event, _body.text, widget.template.language);
      messenger.showSuccess(l10n.smsTemplateSaved);
    });
  }

  Future<void> _reset() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sure = await showConfirmDialog(
      context,
      title: l10n.smsTemplateResetTitle,
      message: l10n.smsTemplateResetMessage,
      confirmLabel: l10n.smsTemplateReset,
      tone: AppTone.warning,
    );
    if (!sure || !mounted) return;
    setState(() => _resetting = true);
    try {
      await ref
          .read(smsTemplateActionsProvider)
          .reset(widget.template.event, widget.template.language);
      messenger.showSuccess(l10n.smsTemplateResetDone);
      navigator.pop(true);
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.smsTemplateResetError),
      );
      if (mounted) setState(() => _resetting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final event = widget.template.event;
    final busy = submitting || _resetting;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting || _resetting,
      values: () => [_body.text],
      child: AppSheetFrame(
        title: event.label(l10n),
        subtitle: event.hint(l10n),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _body,
              label: l10n.smsTemplateText,
              minLines: 3,
              maxLines: 8,
              enabled: !busy && !isReadOnly,
              onChanged: (_) => clearSubmitError(),
            ),
            const SizedBox(height: AppSpacing.s1h),
            Text(
              '${l10n.smsTemplateCounter(_body.text.length, smsSegments(_body.text))}'
              '\n${l10n.smsTemplateSegmentHint}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (event.isCashDesk) ...[
              gap,
              SmsNote(
                icon: LucideIcons.receipt,
                tone: _missingLink ? AppTone.error : AppTone.info,
                text: _missingLink
                    ? l10n.smsTemplateReceiptMissing(smsReceiptLinkPlaceholder)
                    : l10n.smsTemplateReceiptHint(smsReceiptLinkPlaceholder),
              ),
            ],
            if (widget.placeholders.isNotEmpty) ...[
              gap,
              SmsPlaceholderKeys(
                placeholders: widget.placeholders,
                controller: _body,
                enabled: !busy && !isReadOnly,
                onInserted: (_) => clearSubmitError(),
              ),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.smsTemplateSaveError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.smsTemplateSave,
              loading: submitting,
              locked: isReadOnly,
              onPressed: _canSave && !busy ? _save : null,
            ),
            const SizedBox(height: AppSpacing.s2),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.smsTemplateTest,
                    icon: LucideIcons.send,
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.medium,
                    locked: isReadOnly,
                    onPressed: busy
                        ? null
                        : () => SmsTestSheet.show(context, event),
                  ),
                ),
                if (!widget.template.isUsingDefault) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: AppButton(
                      label: l10n.smsTemplateReset,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.medium,
                      loading: _resetting,
                      locked: isReadOnly,
                      onPressed: busy ? null : _reset,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
