import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// A phone button beside a person to ring (a debtor, an absent student, a parent). For now it
/// copies the number and says so: calling straight from the app needs a package the owner has not
/// approved yet (`url_launcher`); then only this widget changes. No number: nothing is drawn.
class PhoneCopyButton extends StatelessWidget {
  const PhoneCopyButton({super.key, required this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context) {
    final number = phone?.trim();
    if (number == null || number.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return AppIconButton(
      icon: LucideIcons.phone,
      tooltip: l10n.phoneCopyTooltip,
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final shown = formatPhone(number);
        await Clipboard.setData(ClipboardData(text: number));
        messenger.showSuccess(l10n.phoneCopied(shown));
      },
    );
  }
}
