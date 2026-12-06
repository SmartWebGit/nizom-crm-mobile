import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

enum ModuleKey { students }

/// Stand-in for a module that is not built yet. Replaced screen by screen as the roadmap goes.
class ModulePlaceholderScreen extends StatelessWidget {
  const ModulePlaceholderScreen({super.key, required this.moduleKey});

  final ModuleKey moduleKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (moduleKey) {
      ModuleKey.students => l10n.navStudents,
    };
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: EmptyState(
              message: l10n.comingSoon,
              icon: LucideIcons.construction,
            ),
          ),
        ),
      ],
    );
  }
}
