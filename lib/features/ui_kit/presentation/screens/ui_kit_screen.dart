import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_buttons_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_controls_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_feedback_section.dart';
import 'package:nizom_crm_mobile/features/ui_kit/presentation/widgets/kit_rows_section.dart';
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
          KitRowsSection(),
          SizedBox(height: AppSpacing.s5),
          KitFeedbackSection(),
          SizedBox(height: AppSpacing.s5),
          KitStatesSection(),
        ],
      ),
      bottomNavigationBar: AppNavBar(
        selectedIndex: _nav,
        onSelected: (index) => setState(() => _nav = index),
        items: const [
          AppNavItem(
            icon: Icons.today_outlined,
            selectedIcon: Icons.today,
            label: 'Today',
            badge: 1,
          ),
          AppNavItem(
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups,
            label: 'Groups',
          ),
          AppNavItem(
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet,
            label: 'Salary',
          ),
          AppNavItem(
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
