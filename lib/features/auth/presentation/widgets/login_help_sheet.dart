import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// Bottom sheet behind "Need help?" on the login screen.
///
/// TODO(center phone): the mockup says "Call the center". There is no centre phone in the app yet
/// and none is invented here. When the backend gives one (and the person has not signed in, so it
/// must be public), add a "Call" button (`tel:`) under the text.
class LoginHelpSheet extends StatelessWidget {
  const LoginHelpSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showAppSheet<void>(context, builder: (_) => const LoginHelpSheet());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.s4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.authNeedHelp, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s2),
            Text(
              l10n.authHelpBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
