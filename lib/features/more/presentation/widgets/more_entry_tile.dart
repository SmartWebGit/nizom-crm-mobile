import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/providers/more_pins_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One line of the "More" tab: a coloured icon tile, the screen's name and a chevron; a tap opens
/// the screen on top of the tab, a long press offers to pin the line on top of the list or to take
/// it down ([pinned]).
class MoreEntryTile extends ConsumerWidget {
  const MoreEntryTile({
    super.key,
    required this.entry,
    this.count = 0,
    this.pinned = false,
  });

  final MoreEntry entry;

  /// What waits on the screen (unmarked lessons, complaints, alerts…); zero shows nothing.
  final int count;
  final bool pinned;

  Future<void> _offerPin(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final toggle = await showAppMenu<bool>(
      context,
      items: [
        AppMenuItem(
          value: true,
          label: pinned ? l10n.moreUnpin : l10n.morePin,
          icon: pinned ? LucideIcons.pinOff : LucideIcons.pin,
        ),
      ],
    );
    if (toggle != true || !context.mounted) return;
    await ref.read(morePinsProvider.notifier).toggle(entry.path);
    messenger.showInfo(pinned ? l10n.moreUnpinnedToast : l10n.morePinnedToast);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tone = context.appColors.soft(entry.tone);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final trailing = (count > 0 || pinned)
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (count > 0) StatusBadge(label: '$count', tone: AppTone.error),
              if (count > 0 && pinned) const SizedBox(width: AppSpacing.s1h),
              if (pinned) Icon(LucideIcons.pin, size: 14, color: muted),
            ],
          )
        : null;
    return AppTile(
      leading: AppIconSquare(
        icon: entry.icon,
        background: tone.background,
        foreground: tone.foreground,
        size: AppIconSquareSize.dense,
      ),
      title: entry.label(context.l10n),
      trailing: trailing,
      onTap: () => context.push(entry.path),
      onLongPress: () => _offerPin(context, ref),
    );
  }
}
