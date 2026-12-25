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

final _dialablePhonePattern = RegExp(r'^\+?[\d\s\-()]+$');
final _digitPattern = RegExp(r'\d');

bool _isDialablePhone(String value) =>
    _dialablePhonePattern.hasMatch(value) && _digitPattern.hasMatch(value);

/// Bottom sheet behind "Need help?" on the login and profile screens.
///
/// Shows a "Call" button when [phone] (default: `SUPPORT_PHONE` from `--dart-define`) is a valid
/// dialable number; hides it when empty or malformed so no broken or invented number is ever shown.
class LoginHelpSheet extends ConsumerStatefulWidget {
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
  ConsumerState<LoginHelpSheet> createState() => _LoginHelpSheetState();
}

class _LoginHelpSheetState extends ConsumerState<LoginHelpSheet> {
  bool _calling = false;

  Future<void> _call(String cleanPhone) async {
    if (_calling) return;
    setState(() => _calling = true);
    try {
      await runPhoneAction(context, ref, PhoneAction.call, cleanPhone);
    } finally {
      if (mounted) setState(() => _calling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cleanPhone = widget.phone.trim();
    final canCall = _isDialablePhone(cleanPhone);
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
          if (canCall) ...[
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: '${l10n.phoneCallTooltip} · ${formatPhone(cleanPhone)}',
              icon: LucideIcons.phone,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: _calling ? null : () => _call(cleanPhone),
            ),
          ],
        ],
      ),
    );
  }
}
