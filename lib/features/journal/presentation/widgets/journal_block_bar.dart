import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_period_header.dart';

/// `‹ Block 2: 15–20 December ▾ ›`: moves between the lesson blocks of a subgroup that studies "by
/// dates"; a tap on the name lists them all, the newest first. The place of the month stepper.
class JournalBlockBar extends StatelessWidget {
  const JournalBlockBar({
    super.key,
    required this.blocks,
    required this.active,
    required this.onChanged,
  });

  /// In date order, not empty.
  final List<JournalBlock> blocks;
  final JournalBlock active;
  final ValueChanged<JournalBlock> onChanged;

  Future<void> _pick(BuildContext anchor) async {
    final picked = await showAppMenu<JournalBlock>(
      anchor,
      items: [
        for (final block in blocks.reversed)
          AppMenuItem(value: block, label: block.name),
      ],
    );
    if (picked != null && picked != active) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final index = blocks.indexOf(active);
    return Builder(
      // The menu hangs from the bar itself, so it needs the bar's own context.
      builder: (anchor) => AppPeriodHeader<DateTime>(
        title: active.name,
        titleValue: active.from,
        titleAction: l10n.journalPickBlock,
        onTitleTap: blocks.length > 1 ? () => _pick(anchor) : null,
        onPrevious: index > 0 ? () => onChanged(blocks[index - 1]) : null,
        onNext: index >= 0 && index < blocks.length - 1
            ? () => onChanged(blocks[index + 1])
            : null,
        previousTooltip: l10n.periodBack,
        nextTooltip: l10n.periodForward,
      ),
    );
  }
}
