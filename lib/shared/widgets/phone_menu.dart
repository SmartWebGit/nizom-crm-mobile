import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/platform/phone_app.dart';
import 'package:nizom_crm_mobile/core/platform/phone_dialer.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// What can be done with a phone number.
enum PhoneAction {
  call(LucideIcons.phone),
  sms(LucideIcons.messageSquare),
  whatsApp(LucideIcons.messageCircle),
  telegram(LucideIcons.send),
  copy(LucideIcons.copy);

  const PhoneAction(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    PhoneAction.call => l10n.phoneCallTooltip,
    PhoneAction.sms => l10n.phoneOwnSms,
    // Names of the apps, the same in every language.
    PhoneAction.whatsApp => 'WhatsApp',
    PhoneAction.telegram => 'Telegram',
    PhoneAction.copy => l10n.phoneCopy,
  };
}

/// The lines of a menu about a number: write from the phone's own SMS, WhatsApp or Telegram, or
/// copy it. A menu of a person adds them under its own lines, [withCall] when there is no phone
/// button beside the person.
List<AppMenuItem<PhoneAction>> phoneMenuItems(
  AppLocalizations l10n, {
  bool withCall = false,
}) => [
  for (final action in PhoneAction.values)
    if (withCall || action != PhoneAction.call)
      AppMenuItem(value: action, label: action.label(l10n), icon: action.icon),
];

/// Does [action] with [phone] and tells when the phone could not. A phone that cannot call gets the
/// number copied instead.
Future<void> runPhoneAction(
  BuildContext context,
  WidgetRef ref,
  PhoneAction action,
  String phone,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final number = phone.trim();

  Future<void> open(PhoneApp app, String name) async {
    final opened = await ref.read(phoneAppOpenerProvider)(app, number);
    if (!opened) messenger.showWarning(l10n.phoneAppFailed(name));
  }

  switch (action) {
    case PhoneAction.call:
      if (await ref.read(phoneDialerProvider)(number)) return;
      await Clipboard.setData(ClipboardData(text: number));
      messenger.showInfo(l10n.phoneCallFailedCopied(formatPhone(number)));
    case PhoneAction.sms:
      await open(PhoneApp.sms, 'SMS');
    case PhoneAction.whatsApp:
      await open(PhoneApp.whatsApp, action.label(l10n));
    case PhoneAction.telegram:
      await open(PhoneApp.telegram, action.label(l10n));
    case PhoneAction.copy:
      await Clipboard.setData(ClipboardData(text: number));
      messenger.showInfo(l10n.phoneCopied(formatPhone(number)));
  }
}
