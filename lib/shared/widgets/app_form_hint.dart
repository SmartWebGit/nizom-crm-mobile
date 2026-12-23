import 'package:material_ui/material_ui.dart';

/// Small print of a form: what the choice or the field above it will do.
class AppFormHint extends StatelessWidget {
  const AppFormHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
