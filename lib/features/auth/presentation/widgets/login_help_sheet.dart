import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_menu.dart';

/// Bottom sheet behind "Need help?" on the login and profile screens.
///
/// Shows a "Call" button when [phone] (default: `SUPPORT_PHONE` from `--dart-define`) is set;
/// hides it when empty so no broken or invented number is ever shown.
class LoginHelpSheet extends ConsumerWidget {
  const LoginHelpSheet({super.key, this.phone = Env.supportPhone});

  final String phone;

  static Future<void> show(
    BuildContext context, {
    String phone = Env.supportPhone,
  }) {
    return showAppSheet<void>(
      context,
      builder: (_) => LoginHelpSheet(phone: phone),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cleanPhone = phone.trim();
    return AppSheetFrame(
      title: l10n.authNeedHelp,
      gap: AppSpacing.s2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.authHelpBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (cleanPhone.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: '${l10n.phoneCallTooltip} · ${formatPhone(cleanPhone)}',
              icon: LucideIcons.phone,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: () =>
                  runPhoneAction(context, ref, PhoneAction.call, cleanPhone),
            ),
          ],
        ],
      ),
    );
  }
}
