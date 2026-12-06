import 'package:material_ui/material_ui.dart';

/// One row of the month table: a fixed height and a thin line under it.
class JournalGridRow extends StatelessWidget {
  const JournalGridRow({super.key, required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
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
