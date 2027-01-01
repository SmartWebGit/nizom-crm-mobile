import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// The bell in the header of "Today" with the number of notifications not seen yet. A failed count just
/// shows no badge: the bell still opens the list.
class TodayBell extends ConsumerWidget {
  const TodayBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unseen =
        ref.watch(unreadNotificationsCountProvider).value?.unseen ?? 0;
    return AppIconButton(
      icon: LucideIcons.bell,
      tooltip: context.l10n.notificationsTitle,
      size: 44,
      badge: unseen,
      onPressed: () async {
        await context.push(AppRoutes.notifications);
        if (context.mounted) ref.invalidate(unreadNotificationsCountProvider);
      },
    );
  }
}
