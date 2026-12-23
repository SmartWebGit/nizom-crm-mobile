import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';

/// One row of the month table: a fixed height and a thin line under it. [own] tints the row of
/// the person who looks (a student's own row), as the selected row of the kit; [divider] is the grey
/// row between the class and those who have left it.
class JournalGridRow extends StatelessWidget {
  const JournalGridRow({
    super.key,
    required this.height,
    required this.child,
    this.own = false,
    this.divider = false,
  });

  final double height;
  final Widget child;
  final bool own;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: own
            ? colors.primarySoft
            : divider
            ? colors.secondaryFill
            : null,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: SizedBox(height: height, child: child),
    );
  }
}
