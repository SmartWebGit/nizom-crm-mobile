import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/login_help_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Need help?" link at the bottom of the login screen; opens [LoginHelpSheet].
class LoginHelpButton extends StatelessWidget {
  const LoginHelpButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.authNeedHelp,
      icon: Icons.headset_mic_outlined,
      variant: AppButtonVariant.text,
      size: AppButtonSize.medium,
      onPressed: () => LoginHelpSheet.show(context),
    );
  }
}
