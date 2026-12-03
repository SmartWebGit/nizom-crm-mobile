import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// "Swipe ›" under the month table while there are columns to the right of what is on screen.
class JournalGridSwipeHint extends StatelessWidget {
  const JournalGridSwipeHint({super.key, required this.more});

  /// Whether there are columns to the right of what is on screen.
  final ValueListenable<bool> more;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: more,
      builder: (context, more, _) => !more
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s1),
              child: Text(
                '${context.l10n.journalSwipeHint} ›',
                textAlign: TextAlign.end,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
    );
  }
}
