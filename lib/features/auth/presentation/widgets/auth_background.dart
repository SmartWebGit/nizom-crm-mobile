import 'package:material_ui/material_ui.dart';

/// Provides the plain themed surface behind authentication screens.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  /// The screen. Its own background has to be transparent.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }
}
