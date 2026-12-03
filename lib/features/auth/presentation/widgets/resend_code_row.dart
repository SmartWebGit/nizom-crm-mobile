import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Send again": a countdown while a new code is not allowed yet, then a button.
class ResendCodeRow extends StatelessWidget {
  const ResendCodeRow({
    super.key,
    required this.secondsLeft,
    required this.busy,
    required this.onResend,
  });

  final int secondsLeft;

  /// Another request is running (verify or resend): the button waits.
  final bool busy;
  final VoidCallback onResend;

  /// `0:42`.
  static String _countdown(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final waiting = secondsLeft > 0;
    return AppButton(
      label: waiting
          ? l10n.forgotResendIn(_countdown(secondsLeft))
          : l10n.forgotResend,
      variant: AppButtonVariant.text,
      size: AppButtonSize.medium,
      onPressed: (waiting || busy) ? null : onResend,
    );
  }
}
