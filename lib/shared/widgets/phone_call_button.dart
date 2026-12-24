import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_menu.dart';

/// A phone button beside a person to ring (a debtor, an absent student, a parent): it opens the
/// phone's dialer with the number. A phone that cannot call gets the number copied instead, and
/// a toast says so. A long press offers the other ways to reach the person ([PhoneAction]): an SMS
/// from the phone, WhatsApp, Telegram, or the number copied. No number: nothing is drawn.
class PhoneCallButton extends ConsumerWidget {
  const PhoneCallButton({super.key, required this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final number = phone?.trim();
    if (number == null || number.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return AppIconButton(
      icon: LucideIcons.phone,
      tooltip: l10n.phoneCallTooltip,
      onPressed: () => runPhoneAction(context, ref, PhoneAction.call, number),
      onLongPress: () async {
        final action = await showAppMenu(context, items: phoneMenuItems(l10n));
        if (action == null || !context.mounted) return;
        await runPhoneAction(context, ref, action, number);
      },
    );
  }
}
