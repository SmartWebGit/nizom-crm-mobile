import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/parent/domain/parent_child.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/parent_relation_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Card showing one linked child: photo/initials, full name, relation, and branch name.
class ParentChildCard extends StatelessWidget {
  const ParentChildCard({
    super.key,
    required this.child,
    this.selected = false,
    this.onTap,
  });

  final ParentChild child;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meta = [
      child.relation.label(l10n),
      if (child.centerName.isNotEmpty) child.centerName,
    ].join(' · ');

    return AppTile(
      title: child.fullName,
      subtitle: meta,
      state: selected ? TileState.selected : TileState.normal,
      showChevron: false,
      leading: UserAvatar(
        name: child.fullName,
        imageUrl: Env.fileUrl(child.imagePath),
        radius: AppSpacing.s5,
      ),
      onTap: onTap,
    );
  }
}
