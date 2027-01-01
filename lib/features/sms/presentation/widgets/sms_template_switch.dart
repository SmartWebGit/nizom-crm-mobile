import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_template.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_templates_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// The on/off switch of one automatic SMS. A cashier (Admin) may switch a cash-desk SMS on but
/// never off: the switch stays on and a tap says why. In "all branches" a change asks first.
class SmsTemplateSwitch extends ConsumerStatefulWidget {
  const SmsTemplateSwitch({super.key, required this.template});

  final SmsTemplate template;

  @override
  ConsumerState<SmsTemplateSwitch> createState() => _SmsTemplateSwitchState();
}

class _SmsTemplateSwitchState extends ConsumerState<SmsTemplateSwitch> {
  bool _busy = false;

  Future<void> _change(bool enabled) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final event = widget.template.event;
    if (ref.read(isReadOnlyProvider)) {
      messenger.showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    if (!enabled &&
        event.isCashDesk &&
        !can(ref.read(currentRoleProvider), AppAction.smsCashDeskDisable)) {
      messenger.showWarning(l10n.smsTemplateCashDeskLocked);
      return;
    }
    final everywhere = ref.read(smsTemplatesAllBranchesProvider);
    if (everywhere) {
      final sure = await showConfirmDialog(
        context,
        title: enabled
            ? l10n.smsTemplateAllOnTitle
            : l10n.smsTemplateAllOffTitle,
        message: l10n.smsTemplateAllMessage,
        confirmLabel: enabled ? l10n.smsTemplateAllOn : l10n.smsTemplateAllOff,
        tone: AppTone.warning,
      );
      if (!sure || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(smsTemplateActionsProvider).toggle(event, enabled);
      messenger.showSuccess(
        enabled ? l10n.smsTemplateOn : l10n.smsTemplateOff,
        // After the question the tap is long gone: say the result aloud.
        event: everywhere ? ToastEvent.saved : ToastEvent.switched,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.smsTemplateToggleError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSwitch(
      value: widget.template.isEnabled,
      onChanged: _busy ? null : _change,
    );
  }
}
