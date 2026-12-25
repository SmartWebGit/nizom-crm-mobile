import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/push_controller.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// Why the app wants to send notifications, shown once per sign-in before Android's own question
/// (Android 13+ shows no push without it). "Включить" asks the system; "Не сейчас" just closes.
class PushPermissionSheet extends ConsumerWidget {
  const PushPermissionSheet({super.key});

  /// Shows the sheet when Android still needs the person's answer; otherwise does nothing.
  static Future<void> showIfNeeded(BuildContext context, WidgetRef ref) async {
    final push = ref.read(pushControllerProvider);
    if (!await push.shouldAskPermission() || !context.mounted) return;
    final allow = await showAppSheet<bool>(
      context,
      builder: (_) => const PushPermissionSheet(),
    );
    await push.answerPermission(allow: allow ?? false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final role = ref.watch(currentRoleProvider);
    return AppSheetFrame(
      title: l10n.pushPermissionTitle,
      gap: AppSpacing.s2,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.pushPermissionAllow,
            icon: LucideIcons.bellRing,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.pushPermissionLater,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
      child: Text(
        // Students and parents hear about lessons, grades and payments, not substitutions and payroll.
        role == Role.student || role == Role.parent
            ? l10n.pushPermissionTextStudent
            : l10n.pushPermissionText,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
