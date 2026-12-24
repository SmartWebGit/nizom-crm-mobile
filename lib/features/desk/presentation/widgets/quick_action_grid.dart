import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/desk/domain/quick_action.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/run_quick_action.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_action_key.dart';

/// The keys of [actions], on the home and in the search. A paused subscription locks those that
/// write.
class QuickActionGrid extends ConsumerWidget {
  const QuickActionGrid({super.key, required this.actions});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final readOnly = ref.watch(isReadOnlyProvider);
    return AppActionGrid(
      children: [
        for (final action in actions)
          AppActionKey(
            icon: action.icon,
            label: action.label(l10n),
            tone: action.tone,
            locked: readOnly && action.writes,
            onTap: () => runQuickAction(context, action),
          ),
      ],
    );
  }
}
