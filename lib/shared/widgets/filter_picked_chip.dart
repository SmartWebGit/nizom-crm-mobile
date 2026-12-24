import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';

/// A filter that was set from a row of the list ("only this student"), not from a sheet of options:
/// a highlighted key with the name and a cross; a tap takes the filter off. The phone's version of
/// the web's `FilterChip`. Show it only while the filter is on.
class FilterPickedChip extends StatelessWidget {
  const FilterPickedChip({
    super.key,
    required this.label,
    required this.onClear,
  });

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => FilterChipKey(
    label: label,
    icon: LucideIcons.x,
    active: true,
    semanticLabel: '${context.l10n.filterReset}: $label',
    onTap: onClear,
  );
}
