import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// Quick links to the modules this role can open (home and profile are already in the bottom bar).
class ModuleLinks extends StatelessWidget {
  const ModuleLinks({super.key, required this.role});

  final Role role;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final modules = visibleModules(role)
        .where(
          (module) =>
              module.path != AppRoutes.home && module.path != AppRoutes.profile,
        )
        .toList();

    if (modules.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s6),
        child: EmptyState(message: l10n.comingSoon),
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.s3,
      crossAxisSpacing: AppSpacing.s3,
      childAspectRatio: 1.5,
      children: [
        for (final module in modules)
          AppCard(
            onTap: () => context.go(module.path),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  module.icon,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  module.label(l10n),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
