import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_skeletonizer.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Canvas sheet "Загрузка, пусто, ошибка, только просмотр".
class KitStatesSection extends StatelessWidget {
  const KitStatesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return KitSection(
      title: 'Loading, empty, error, read-only',
      children: [
        const SkeletonTileList(),
        // A real row drawn as a skeleton: what a paged list shows on its first load.
        const AppSkeletonizer(
          child: AppTile(
            title: 'English Intermediate B1',
            subtitle: 'Mentor Full Name · 12 students',
            leading: Icon(LucideIcons.users),
          ),
        ),
        EmptyState(
          message: 'No lessons today',
          hint: 'Next: tomorrow at 10:00',
          icon: LucideIcons.calendar,
          actionLabel: 'Open schedule',
          onAction: () {},
          // The section is already a white card.
          framed: false,
        ),
        ErrorState(
          title: 'Could not load the journal',
          message: 'Check the internet and try again',
          onRetry: () {},
        ),
        const ReadOnlyBanner(),
        AppButton(label: 'Save journal', locked: true, onPressed: () {}),
        const SizedBox(height: AppSpacing.s1),
      ],
    );
  }
}
