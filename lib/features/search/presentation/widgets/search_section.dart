import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A titled part of the search with its own gap below, so a part that is not there leaves no trace.
class SearchSection extends StatelessWidget {
  const SearchSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionDivider(label: label),
          const SizedBox(height: AppSpacing.s2),
          child,
        ],
      ),
    );
  }
}
