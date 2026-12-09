import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_options_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_options_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Bottom sheet for `Role.superAdmin` to switch the active center (`selectedCenterIdProvider`).
class CenterPickerSheet extends ConsumerWidget {
  const CenterPickerSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppSheet<bool>(context, builder: (_) => const CenterPickerSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final center = ref.read(selectedCenterIdProvider.notifier);

    return ref
        .watch(centerOptionsProvider)
        .when(
          loading: () => AppSheetFrame(
            title: l10n.fieldCenter,
            subtitle: l10n.centerSubtitle,
            child: const SkeletonTileList(avatar: false),
          ),
          error: (error, _) => AppSheetFrame(
            title: l10n.fieldCenter,
            subtitle: l10n.centerSubtitle,
            child: BlockErrorCard(
              message: errorMessage(l10n, error),
              onRetry: () => ref.invalidate(centerOptionsProvider),
            ),
          ),
          data: (centers) => ProfileOptionsSheet<int?>(
            title: l10n.fieldCenter,
            subtitle: l10n.centerSubtitle,
            selected: ref.watch(selectedCenterIdProvider),
            onPicked: center.select,
            options: [
              ProfileOption(value: null, label: l10n.allCenters),
              for (final option in centers)
                ProfileOption(value: option.id, label: option.name),
            ],
          ),
        );
  }
}
