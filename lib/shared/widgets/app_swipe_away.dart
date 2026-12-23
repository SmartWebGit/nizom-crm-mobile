import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A row of a list that can be pushed away to the left (a notification). The plate that opens under
/// it says what will happen ([icon] and [label]); a tick tells that the finger has gone far enough.
///
/// [onRemove] does the work while the row waits aside and answers whether it may go: on `false` the
/// row slides back (the caller has said why). Then the list drops the row itself: `PagedListView`
/// with `itemKey` closes the place smoothly. A screen reader has the same action in the menu of the
/// row, no swipe needed.
class AppSwipeAway extends StatelessWidget {
  const AppSwipeAway({
    super.key,
    required this.id,
    required this.icon,
    required this.label,
    required this.onRemove,
    required this.child,
  });

  /// Tells this row from the others of the list.
  final Object id;
  final IconData icon;
  final String label;
  final Future<bool> Function() onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.appColors.soft(AppTone.neutral);
    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: label): onRemove},
      child: Dismissible(
        key: ValueKey(id),
        direction: DismissDirection.endToStart,
        movementDuration: AppMotion.resolve(context, AppMotion.base),
        // The list closes the place of the row, not this widget.
        resizeDuration: null,
        onUpdate: (details) {
          if (details.reached != details.previousReached) AppHaptics.tick();
        },
        confirmDismiss: (_) => onRemove(),
        background: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: look.background,
              borderRadius: AppRadius.mdBorder,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(icon, size: 18, color: look.foreground),
                  const SizedBox(width: AppSpacing.s2),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: look.foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
