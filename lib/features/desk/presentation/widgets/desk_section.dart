import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A titled block of the staff home that is there only when it has something to say: it brings its
/// own gap above and its divider, so an empty one leaves no trace.
class DeskSection extends StatelessWidget {
  const DeskSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: title),
        const SizedBox(height: AppSpacing.s2),
        child,
      ],
    );
  }
}
