import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// One row of the profile: an icon tile, the title, a long value under it ([subtitle]) or a short
/// one before the chevron ([value]). [locked]: the subscription is paused, a lock stands instead of
/// the chevron and a tap says why. [toggle]: an on/off setting, a switch stands instead of the
/// chevron and a tap on the row flips it too.
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.value,
    this.locked = false,
    this.toggle,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;
  final String? value;
  final bool locked;
  final bool? toggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    // A toggle row reads as a switch, on or off (null for the other rows: no such flag).
    return Semantics(
      toggled: toggle,
      child: AppTile(
        title: title,
        subtitle: subtitle,
        // Two lines: Tajik titles are long and must not be cut.
        titleMaxLines: 2,
        leading: ProfileIconTile(icon: icon),
        onTap: locked
            ? () =>
                  ScaffoldMessenger.of(context)
                      .showWarning(context.l10n.subscriptionReadOnlyBanner)
            : onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null) ...[
              Text(
                value!,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(width: AppSpacing.s1),
            ],
            if (toggle case final on?)
              // The row is the control for a screen reader (toggled below), not the switch too.
              ExcludeSemantics(
                child: Switch(value: on, onChanged: (_) => onTap()),
              )
            else
              Icon(
                locked ? LucideIcons.lock : LucideIcons.chevronRight,
                size: locked ? 20 : 22,
                color: muted,
              ),
          ],
        ),
      ),
    );
  }
}
