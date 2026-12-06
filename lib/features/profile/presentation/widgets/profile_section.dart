import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A named group of profile rows ("Account", "App").
class ProfileSection extends StatelessWidget {
  const ProfileSection({super.key, required this.label, required this.rows});

  final String label;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: label),
        const SizedBox(height: AppSpacing.s2),
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          row,
        ],
        const SizedBox(height: AppSpacing.s4),
      ],
    );
  }
}
