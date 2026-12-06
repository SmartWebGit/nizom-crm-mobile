import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// "Nizom 1.0.0" under "Sign out". Debug builds: a long press opens the living UI kit.
class ProfileVersionLabel extends StatelessWidget {
  const ProfileVersionLabel({super.key});

  /// Matches `version` in `pubspec.yaml` (`1.0.0+1`).
  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: kDebugMode ? () => context.push(AppRoutes.uiKit) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: Text(
          '${context.l10n.appName} $appVersion',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
