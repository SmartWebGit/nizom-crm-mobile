import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_templates_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Test SMS": the event's text to one number, in the branch's language, even when it is off.
class SmsTestSheet extends ConsumerStatefulWidget {
  const SmsTestSheet({super.key, required this.event});

  final SmsEventType event;

  static Future<void> show(BuildContext context, SmsEventType event) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => SmsTestSheet(event: event),
      );

  @override
  ConsumerState<SmsTestSheet> createState() => _SmsTestSheetState();
}

class _SmsTestSheetState extends ConsumerState<SmsTestSheet>
    with SheetSubmit<SmsTestSheet> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  String get _normalizedPhone {
    final raw = _phone.text.trim();
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    return raw.startsWith('+') ? '+$digits' : digits;
  }

  int get _digitCount => _phone.text.replaceAll(RegExp(r'\D'), '').length;

  Future<void> _send() async {
    if (_digitCount < 9) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      await ref
          .read(smsTemplateActionsProvider)
          .test(widget.event, _normalizedPhone);
      messenger.showSuccess(l10n.smsTestSent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    return UnsavedSheetGuard(
      values: () => [_phone.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.smsTemplateTest,
        subtitle: widget.event.label(l10n),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.smsTestHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            AppTextField(
              controller: _phone,
              label: l10n.smsTestPhone,
              hint: '992 900 00 00 00', // design-ok: a phone number, not a text
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]')),
              ],
              enabled: !submitting,
              onChanged: (_) => clearSubmitError(),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.s3),
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.smsTestError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.smsTestSend,
              loading: submitting,
              locked: isReadOnly,
              onPressed: _digitCount < 9 || submitting ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
