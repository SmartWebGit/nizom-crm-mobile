import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// The first [deskPreviewRows] rows of a home block; "Show all" ([showAllLabel]) unfolds the rest in
/// place.
class DeskPreviewList extends StatefulWidget {
  const DeskPreviewList({
    super.key,
    required this.rows,
    required this.showAllLabel,
  });

  final List<Widget> rows;
  final String Function(int count) showAllLabel;

  @override
  State<DeskPreviewList> createState() => _DeskPreviewListState();
}

class _DeskPreviewListState extends State<DeskPreviewList> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    final shown = _all ? rows : rows.take(deskPreviewRows).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in shown.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          row,
        ],
        if (shown.length < rows.length) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: widget.showAllLabel(rows.length),
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: () => setState(() => _all = true),
          ),
        ],
      ],
    );
  }
}
