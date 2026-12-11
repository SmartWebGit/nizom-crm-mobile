import 'package:material_ui/material_ui.dart';

/// One figure of a staff home card: a small label, the value and a muted hint under it
/// ("yesterday 1 200 TJS").
class DeskFigure extends StatelessWidget {
  const DeskFigure({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.color,
  });

  final String label;
  final String value;
  final String? hint;

  /// The value's tone (income green, a loss red); `null` is the usual text color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final note = hint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
        ),
        if (note != null)
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
      ],
    );
  }
}
