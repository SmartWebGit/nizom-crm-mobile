import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/platform/phone_dialer.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// A phone button beside a person to ring (a debtor, an absent student, a parent): it opens the
/// phone's dialer with the number. A phone that cannot call gets the number copied instead, and
/// a toast says so. No number: nothing is drawn.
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
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final dialed = await ref.read(phoneDialerProvider)(number);
        if (dialed) return;
        await Clipboard.setData(ClipboardData(text: number));
        messenger.showInfo(l10n.phoneCallFailedCopied(formatPhone(number)));
      },
    );
  }
}
