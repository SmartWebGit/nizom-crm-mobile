import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/settings/domain/notification_setting.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// One kind of notification with its switch; a required one stays on and says why on a tap.
class NotificationSettingTile extends ConsumerStatefulWidget {
  const NotificationSettingTile({super.key, required this.setting});

  final NotificationSetting setting;

  @override
  ConsumerState<NotificationSettingTile> createState() =>
      _NotificationSettingTileState();
}

class _NotificationSettingTileState
    extends ConsumerState<NotificationSettingTile> {
  bool _busy = false;

  Future<void> _change(bool enabled) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (widget.setting.mandatory) {
      messenger.showWarning(l10n.settingsNotificationsMandatoryLocked);
      return;
    }
    if (ref.read(isReadOnlyProvider)) {
      messenger.showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(settingsActionsProvider)
          .setNotification(widget.setting.type, enabled);
      messenger.showSuccess(
        enabled ? l10n.settingsNotificationOn : l10n.settingsNotificationOff,
        event: ToastEvent.switched,
      );
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(
          l10n,
          error,
          fallback: l10n.settingsNotificationError,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final setting = widget.setting;
    return AppTile(
      title: setting.name,
      titleMaxLines: 2,
      showChevron: false,
      bottom: setting.mandatory
          ? StatusBadge(
              label: l10n.settingsNotificationsMandatory,
              tone: AppTone.info,
            )
          : null,
      trailing: AppSwitch(
        value: setting.isEnabled,
        onChanged: _busy ? null : _change,
      ),
    );
  }
}
