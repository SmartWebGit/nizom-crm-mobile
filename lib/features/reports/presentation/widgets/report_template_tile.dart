import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_period_preset_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A saved template in the list (web `TemplateRow`): its name, "Shared" on a template of the
/// branch, the period and who made it. A tap opens the report with it, "⋯" ([onMore]) edits or deletes.
class ReportTemplateTile extends StatelessWidget {
  const ReportTemplateTile({
    super.key,
    required this.template,
    required this.selected,
    required this.onTap,
    this.onMore,
  });

  final ReportTemplate template;

  /// The report on screen is already asked for with this template.
  final bool selected;
  final VoidCallback onTap;

  /// `null` for a template the person may not change; gets the key the menu hangs on.
  final ValueChanged<BuildContext>? onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final caption = [
      if (template.isShared) l10n.reportsTemplateShared,
      ?template.periodPreset?.label(l10n),
      ?template.ownerName,
    ].join(' · ');
    return AppTile(
      title: template.name,
      titleMaxLines: 2,
      subtitle: caption.isEmpty ? null : caption,
      state: selected ? TileState.selected : TileState.normal,
      showChevron: false,
      trailing: onMore == null
          ? null
          : Builder(
              builder: (anchor) => AppIconButton(
                icon: LucideIcons.ellipsis,
                tooltip: l10n.groupMoreActions,
                variant: AppIconButtonVariant.secondary,
                onPressed: () => onMore!(anchor),
              ),
            ),
      onTap: onTap,
    );
  }
}
