import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_card_provider.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/widgets/center_language_tile.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/receipt_agent_sheet.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/receipt_agent_tile.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/receipt_pairing_sheet.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/receipt_settings_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Receipt printers": the branch's printers with their status (checked again every half
/// minute while the screen is open), connecting a new one by code, and the receipt's settings.
class PrintersScreen extends ConsumerStatefulWidget {
  const PrintersScreen({super.key});

  @override
  ConsumerState<PrintersScreen> createState() => _PrintersScreenState();
}

class _PrintersScreenState extends ConsumerState<PrintersScreen> {
  Timer? _poll;

  static const _pollEvery = Duration(
    seconds: 30,
  ); // design-ok: a timer, not an animation

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(
      _pollEvery,
      (_) => ref.invalidate(receiptAgentsProvider),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(centerCardProvider)
      ..invalidate(receiptAgentsProvider)
      ..invalidate(receiptSettingsProvider);
    try {
      await ref.read(receiptAgentsProvider.future);
    } on Object {
      // The block shows its own error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasBranch = ref.watch(settingsHasBranchProvider);
    const gap = SizedBox(height: AppSpacing.s3);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.settingsPrintersTitle),
      ),
      body: !hasBranch
          ? EmptyState(
              message: l10n.settingsPickBranch,
              icon: LucideIcons.building2,
            )
          : AppRefresh(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: context.screenPadding,
                children: [
                  const ReadOnlyBanner(),
                  Text(
                    l10n.settingsPrintersHint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  gap,
                  SectionDivider(label: l10n.settingsPrintersSection),
                  AsyncValueView<List<ReceiptAgent>>(
                    value: ref.watch(receiptAgentsProvider),
                    onRetry: () => ref.invalidate(receiptAgentsProvider),
                    loading: const SkeletonTileList(itemCount: 2),
                    data: (agents) => agents.isEmpty
                        ? EmptyState(
                            message: l10n.settingsPrintersEmpty,
                            icon: LucideIcons.printer,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final agent in agents) ...[
                                ReceiptAgentTile(
                                  agent: agent,
                                  onTap: () =>
                                      ReceiptAgentSheet.show(context, agent),
                                ),
                                const SizedBox(height: AppSpacing.s1h),
                              ],
                            ],
                          ),
                  ),
                  gap,
                  AppButton(
                    label: l10n.settingsPrinterAdd,
                    icon: LucideIcons.plus,
                    variant: AppButtonVariant.outline,
                    locked: ref.watch(isReadOnlyProvider),
                    onPressed: () => ReceiptPairingSheet.show(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  SectionDivider(label: l10n.settingsReceiptTitle),
                  const ReceiptSettingsTile(),
                  const SizedBox(height: AppSpacing.s1h),
                  const CenterLanguageTile(),
                ],
              ),
            ),
    );
  }
}
