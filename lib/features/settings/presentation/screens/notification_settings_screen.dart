import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/settings/domain/notification_setting.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/notification_setting_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Branch notifications": every kind by section with its switch for the whole branch.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  /// The kinds by section, sections in the order they first come.
  static Iterable<List<NotificationSetting>> _byCategory(
    List<NotificationSetting> settings,
  ) {
    final groups = <String, List<NotificationSetting>>{};
    for (final setting in settings) {
      (groups[setting.category] ??= []).add(setting);
    }
    return groups.values;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasBranch = ref.watch(settingsHasBranchProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.settingsNotificationsTitle),
      ),
      body: !hasBranch
          ? EmptyState(
              message: l10n.settingsPickBranch,
              icon: LucideIcons.building2,
            )
          : AppRefresh(
              onRefresh: () async {
                ref.invalidate(notificationSettingsProvider);
                try {
                  await ref.read(notificationSettingsProvider.future);
                } on Object {
                  // The list shows its own error.
                }
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.screenPadding,
                children: [
                  const ReadOnlyBanner(),
                  Text(
                    l10n.settingsNotificationsHint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  AsyncValueView<List<NotificationSetting>>(
                    value: ref.watch(notificationSettingsProvider),
                    onRetry: () => ref.invalidate(notificationSettingsProvider),
                    loading: const SkeletonTileList(),
                    data: (settings) => settings.isEmpty
                        ? EmptyState(
                            message: l10n.settingsNotificationsEmpty,
                            icon: LucideIcons.bellOff,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final group in _byCategory(settings)) ...[
                                SectionDivider(label: group.first.categoryName),
                                for (final setting in group) ...[
                                  NotificationSettingTile(setting: setting),
                                  const SizedBox(height: AppSpacing.s1h),
                                ],
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
