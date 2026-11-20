import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_options_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Bottom sheet for `Role.superAdmin` to switch the active center (`selectedCenterIdProvider`).
class CenterPickerSheet extends ConsumerWidget {
  const CenterPickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // Root navigator: otherwise the sheet opens inside the shell and the floating nav bar covers it.
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const CenterPickerSheet(),
    );
  }

  void _select(BuildContext context, WidgetRef ref, int? centerId) {
    ref.read(selectedCenterIdProvider.notifier).select(centerId);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selectedId = ref.watch(selectedCenterIdProvider);
    final centers = ref.watch(centerOptionsProvider);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              0,
              AppSpacing.screenH,
              AppSpacing.s2,
            ),
            child: Text(l10n.fieldCenter, style: theme.textTheme.titleMedium),
          ),
          Flexible(
            child: AsyncValueView(
              value: centers,
              onRetry: () => ref.invalidate(centerOptionsProvider),
              loading: const Padding(
                padding: EdgeInsets.all(AppSpacing.screenH),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SkeletonBox(height: 44),
                    SizedBox(height: AppSpacing.s2),
                    SkeletonBox(height: 44),
                  ],
                ),
              ),
              data: (options) => ListView.builder(
                shrinkWrap: true,
                itemCount: options.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final isAll = selectedId == null;
                    return ListTile(
                      title: Text(l10n.allCenters),
                      selected: isAll,
                      trailing: isAll ? const Icon(Icons.check) : null,
                      onTap: () => _select(context, ref, null),
                    );
                  }
                  final option = options[index - 1];
                  final isSelected = option.id == selectedId;
                  return ListTile(
                    title: Text(option.name),
                    selected: isSelected,
                    trailing: isSelected ? const Icon(Icons.check) : null,
                    onTap: () => _select(context, ref, option.id),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
