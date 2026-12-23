import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/current_lesson_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';

/// "Start a new block": the running block with how many lessons it has left, and what the switch
/// does to the dates added after it (the web's `StartNewBlockField`). Off: they continue it.
class StartNewBlockRow extends StatelessWidget {
  const StartNewBlockRow({
    super.key,
    required this.block,
    required this.value,
    required this.onChanged,
  });

  final CurrentLessonBlock block;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.clustersNewBlock, style: theme.textTheme.bodyMedium),
              Text(
                l10n.clustersBlockCurrent(block.name, block.lessonsLeft),
                style: muted,
              ),
              Text(
                value
                    ? l10n.clustersBlockStarts(formatDate(block.to))
                    : l10n.clustersBlockContinues,
                style: muted,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}
