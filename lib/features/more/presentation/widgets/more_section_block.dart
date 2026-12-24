import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/more/domain/more_entry.dart';
import 'package:nizom_crm_mobile/features/more/presentation/widgets/more_entry_tile.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// One group of "More": its name and its lines.
class MoreSectionBlock extends ConsumerWidget {
  const MoreSectionBlock({
    super.key,
    required this.label,
    required this.entries,
    this.pinned = false,
  });

  final String label;
  final List<MoreEntry> entries;

  /// The group of the lines the person pinned.
  final bool pinned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unmarked = ref.watch(unmarkedCountProvider).value ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: label),
        for (final entry in entries)
          Padding(
            key: ValueKey(entry.path),
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: MoreEntryTile(
              entry: entry,
              pinned: pinned,
              count: entry.path == AppRoutes.unmarkedLessons ? unmarked : 0,
            ),
          ),
      ],
    );
  }
}
