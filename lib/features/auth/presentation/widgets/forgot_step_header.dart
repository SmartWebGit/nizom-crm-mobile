import 'package:material_ui/material_ui.dart';

/// The explaining line at the top of a "forgot password" step.
class ForgotStepHeader extends StatelessWidget {
  const ForgotStepHeader({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
