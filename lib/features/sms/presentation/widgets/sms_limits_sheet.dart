import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_settings.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_quiet_hours_field.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The branch's limits of campaigns: SMS a day, SMS per person, quiet hours. A SuperAdmin only
/// reads them: the branch sets them, and they do not apply to the SuperAdmin.
class SmsLimitsSheet extends ConsumerStatefulWidget {
  const SmsLimitsSheet({super.key, required this.settings});

  final SmsCampaignSettings settings;

  static Future<void> show(
    BuildContext context,
    SmsCampaignSettings settings,
  ) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => SmsLimitsSheet(settings: settings),
  );

  @override
  ConsumerState<SmsLimitsSheet> createState() => _SmsLimitsSheetState();
}

class _SmsLimitsSheetState extends ConsumerState<SmsLimitsSheet>
    with SheetSubmit<SmsLimitsSheet> {
  final _form = GlobalKey<FormState>();
  late final _daily = TextEditingController(
    text: widget.settings.dailySmsLimit?.toString() ?? '',
  );
  late final _maxParts = TextEditingController(
    text: '${widget.settings.maxPartsPerMessage}',
  );
  late TimeOfDay? _quietFrom = parseTime(widget.settings.quietHoursStart);
  late TimeOfDay? _quietTo = parseTime(widget.settings.quietHoursEnd);

  @override
  void dispose() {
    _daily.dispose();
    _maxParts.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = validateForm(_form);
    if (!valid || (_quietFrom != null && _quietFrom == _quietTo)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final quiet = _quietFrom != null && _quietTo != null;
    final settings = SmsCampaignSettings(
      dailySmsLimit: int.tryParse(_daily.text.trim()),
      maxPartsPerMessage: int.parse(_maxParts.text.trim()),
      quietHoursStart: quiet ? formatTime(_quietFrom) : null,
      quietHoursEnd: quiet ? formatTime(_quietTo) : null,
    );
    await submitAndClose(() async {
      await ref.read(smsActionsProvider).saveSettings(settings);
      messenger.showSuccess(l10n.smsLimitsSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final readOnly = ref.watch(currentRoleProvider) == Role.superAdmin;
    final enabled = !readOnly && !submitting;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      values: () => [_daily.text, _maxParts.text, _quietFrom, _quietTo],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.smsLimitsTitle,
        footer: readOnly
            ? null
            : AppButton(
                label: l10n.smsLimitsSave,
                loading: submitting,
                locked: ref.watch(isReadOnlyProvider),
                onPressed: submitting ? null : _save,
              ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                readOnly ? l10n.smsLimitsReadOnly : l10n.smsLimitsHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              gap,
              AppTextField(
                controller: _daily,
                label: l10n.smsLimitsDaily,
                hint: l10n.smsLimitsDailyHint,
                enabled: enabled,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => clearSubmitError(),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final number = int.tryParse(text);
                  return number == null || number < 1
                      ? l10n.smsLimitsDailyError
                      : null;
                },
              ),
              gap,
              AppTextField(
                controller: _maxParts,
                label: l10n.smsLimitsMaxParts,
                enabled: enabled,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => clearSubmitError(),
                validator: (value) {
                  final number = int.tryParse(value?.trim() ?? '');
                  return number == null ||
                          number < 1 ||
                          number > SmsCampaignSettings.maxPartsLimit
                      ? l10n.smsLimitsMaxPartsError
                      : null;
                },
              ),
              gap,
              SmsQuietHoursField(
                from: _quietFrom,
                to: _quietTo,
                enabled: enabled,
                onChanged: (from, to) => setState(() {
                  _quietFrom = from;
                  _quietTo = to;
                  clearSubmitError();
                }),
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.smsLimitsError,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
