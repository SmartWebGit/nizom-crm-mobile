import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A field with its label printed above it (DESIGN.md: "label над полем"). The label stays
/// visible while the field is empty, focused or filled; what the field says inside is a
/// placeholder (`hintText`), not the label.
///
/// Screen readers read [label] as the name of [child] (the visible text is hidden from them, so
/// it is not announced twice).
class AppLabeledField extends StatelessWidget {
  const AppLabeledField({
    super.key,
    required this.label,
    required this.child,
    this.enabled = true,
  });

  final String label;
  final Widget child;

  /// `false` mutes the label together with the disabled field.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: enabled ? scheme.onSurface : scheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: style)),
        const SizedBox(height: AppSpacing.s1h),
        Semantics(label: label, child: child),
      ],
    );
  }
}
