import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_buttons_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_controls_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_feedback_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_figures_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_pickers_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_rows_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_splash_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_states_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';

/// The living UI kit (debug builds only, DESIGN.md "Где это в коде"): every shared component on one
/// screen, in the order of the canvas sheets, so the look can be checked on a phone in both themes.
/// Not shown to users, so its sample texts are not translated.
class UiKitScreen extends StatefulWidget {
  const UiKitScreen({super.key});

  @override
  State<UiKitScreen> createState() => _UiKitScreenState();
}

class _UiKitScreenState extends State<UiKitScreen> {
  int _nav = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UI kit')),
      body: ListView(
        padding: context.screenPadding,
        children: const [
          KitButtonsSection(),
          SizedBox(height: AppSpacing.s5),
          KitControlsSection(),
          SizedBox(height: AppSpacing.s5),
          KitPickersSection(),
          SizedBox(height: AppSpacing.s5),
          KitRowsSection(),
          SizedBox(height: AppSpacing.s5),
          KitFiguresSection(),
          SizedBox(height: AppSpacing.s5),
          KitFeedbackSection(),
          SizedBox(height: AppSpacing.s5),
          KitStatesSection(),
          SizedBox(height: AppSpacing.s5),
          KitSplashSection(),
        ],
      ),
      bottomNavigationBar: AppNavBar(
        selectedIndex: _nav,
        onSelected: (index) => setState(() => _nav = index),
        items: const [
          AppNavItem(
            icon: LucideIcons.calendarDays,
            selectedIcon: LucideIcons600.calendarDays,
            label: 'Today',
            badge: 1,
          ),
          AppNavItem(
            icon: LucideIcons.users,
            selectedIcon: LucideIcons600.users,
            label: 'Groups',
          ),
          AppNavItem(
            icon: LucideIcons.wallet,
            selectedIcon: LucideIcons600.wallet,
            label: 'Salary',
          ),
          AppNavItem(
            icon: LucideIcons.user,
            selectedIcon: LucideIcons600.user,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
