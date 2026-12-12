import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One line of the "More" tab: a coloured icon tile, the screen's name and a chevron; a tap opens
/// the screen on top of the tab.
class MoreEntryTile extends StatelessWidget {
  const MoreEntryTile({super.key, required this.entry});

  final MoreEntry entry;

  @override
  Widget build(BuildContext context) {
    final tone = context.appColors.soft(entry.tone);
    return AppTile(
      leading: AppIconSquare(
        icon: entry.icon,
        background: tone.background,
        foreground: tone.foreground,
        size: AppIconSquareSize.dense,
      ),
      title: entry.label(context.l10n),
      onTap: () => context.push(entry.path),
    );
  }
}
