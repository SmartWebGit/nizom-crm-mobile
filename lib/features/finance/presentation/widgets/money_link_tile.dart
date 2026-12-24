import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A row of a sheet that leaves it for a card ([link]). For a role the card is closed to, the row
/// only tells the name.
class MoneyLinkTile extends ConsumerWidget {
  const MoneyLinkTile({super.key, required this.link});

  final MoneyLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tone = context.appColors.soft(AppTone.info);
    final role = ref.watch(currentRoleProvider);
    return AppTile(
      title: link.title,
      titleMaxLines: 2,
      subtitle: link.caption,
      leading: AppIconSquare(
        icon: link.icon,
        background: tone.background,
        foreground: tone.foreground,
      ),
      onTap: role == null || !canAccessPath(role, link.path)
          ? null
          : () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              router.push(link.path);
            },
    );
  }
}
