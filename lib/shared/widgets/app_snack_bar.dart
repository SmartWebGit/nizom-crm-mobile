import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// What a snack bar reports; sets its icon and color.
enum AppSnackTone { success, error, info }

/// The app's short messages at the bottom of the screen: a dark slate plate with an icon that says
/// at a glance whether it worked (green check), failed (red mark) or is just news (info). A new
/// message replaces the one on screen instead of queueing behind it. Success also gives a light
/// tap of the vibration motor.
///
/// Read the messenger before an `await` (`final messenger = ScaffoldMessenger.of(context)`), then:
/// `messenger.showSuccess(l10n.journalSaved)` or `messenger.showError(errorMessage(l10n, e))`.
extension AppSnackBar on ScaffoldMessengerState {
  void showSuccess(String message) {
    HapticFeedback.lightImpact();
    _show(message, AppSnackTone.success);
  }

  void showError(String message) => _show(message, AppSnackTone.error);

  void showInfo(String message) => _show(message, AppSnackTone.info);

  void _show(String message, AppSnackTone tone) {
    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        content: _SnackContent(message: message, tone: tone),
      ),
    );
  }
}

class _SnackContent extends StatelessWidget {
  const _SnackContent({required this.message, required this.tone});

  final String message;
  final AppSnackTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final (IconData icon, Color color) = switch (tone) {
      AppSnackTone.success => (Icons.check_circle_rounded, colors.snackSuccess),
      AppSnackTone.error => (Icons.error_rounded, colors.snackError),
      AppSnackTone.info => (Icons.info_rounded, scheme.inversePrimary),
    };

    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: AppSpacing.s3),
        Expanded(child: Text(message)),
      ],
    );
  }
}
