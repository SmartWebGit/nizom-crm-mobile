import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/greeting_card.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/module_links.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    return ListView(
      padding: context.screenPadding,
      children: [
        GreetingCard(user: user),
        const SizedBox(height: AppSpacing.s4),
        ModuleLinks(role: user.role),
      ],
    );
  }
}
