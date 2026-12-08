import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// One language on the language choice: flag, the language's own name, a check mark on the picked
/// one (the row is "selected", so the choice is not shown by color alone).
class LanguageChoiceTile extends StatelessWidget {
  const LanguageChoiceTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      title: option.nativeName,
      leading: LanguageFlag(asset: option.flagAsset),
      state: selected ? TileState.selected : TileState.normal,
      showChevron: false,
      trailing: selected
          ? Icon(
              LucideIcons.check,
              size: 22,
              color: context.appColors.primaryText,
            )
          : null,
      onTap: onTap,
    );
  }
}
