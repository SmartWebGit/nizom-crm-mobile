import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Need help?" link at the bottom of the login screen; opens [LoginHelpSheet].
class LoginHelpButton extends StatelessWidget {
  const LoginHelpButton({super.key, this.enabled = true});

  /// `false` while the form is being sent.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.authNeedHelp,
      icon: LucideIcons.headset,
      variant: AppButtonVariant.text,
      size: AppButtonSize.medium,
      onPressed: enabled ? () => LoginHelpSheet.show(context) : null,
    );
  }
}
