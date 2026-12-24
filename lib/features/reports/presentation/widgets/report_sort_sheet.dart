import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_column_spec.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_sort.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_sort_text.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// "Sort": the columns the report can go by and which way, in words that fit the column ("newest
/// first", "A - Z"). The phone's version of the web's tapped column headers. Closes with the order,
/// `null` inside for the report's own one.
class ReportSortSheet extends StatefulWidget {
  const ReportSortSheet({
    super.key,
    required this.columns,
    required this.value,
    this.own,
  });

  /// Only the ones the server can sort by.
  final List<ReportColumnSpec> columns;
  final ReportSort? value;

  /// The report's own order, told under "Usual order"; `null` when it is not known.
  final ReportSort? own;

  static Future<SheetChoice<ReportSort>?> show(
    BuildContext context, {
    required List<ReportColumnSpec> columns,
    required ReportSort? value,
    ReportSort? own,
  }) => showAppSheet<SheetChoice<ReportSort>>(
    context,
    builder: (_) => ReportSortSheet(columns: columns, value: value, own: own),
  );

  @override
  State<ReportSortSheet> createState() => _ReportSortSheetState();
}

class _ReportSortSheetState extends State<ReportSortSheet> {
  late ReportSort? _sort = widget.value;

  ReportColumnSpec? _columnOf(ReportSort? sort) =>
      widget.columns.where((column) => column.key == sort?.key).firstOrNull;

  /// "Paid on, newest first": what "Usual order" means here.
  String? _ownCaption(AppLocalizations l10n) {
    final column = _columnOf(widget.own);
    if (column == null) return null;
    final direction = sortDirectionText(
      l10n,
      column.type,
      widget.own!.descending,
    );
    return '${column.title} · $direction';
  }

  /// Another column starts with the way that is usually wanted: the newest, the largest, from A.
  void _pick(ReportColumnSpec column) {
    if (column.key == _sort?.key) return;
    setState(
      () => _sort = ReportSort(column.key, descending: !column.type.isText),
    );
  }

  Widget _row(
    String label, {
    required bool selected,
    required VoidCallback onTap,
    String? caption,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
    child: AppTile(
      title: label,
      titleMaxLines: 2,
      subtitle: caption,
      state: selected ? TileState.selected : TileState.normal,
      showChevron: false,
      trailing: selected
          ? Icon(
              LucideIcons.check,
              size: 22,
              color: context.appColors.primaryText,
            )
          : null,
      onTap: onTap,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sort = _sort;
    final column = _columnOf(sort);

    return AppSheetFrame(
      title: l10n.groupsSortTitle,
      footer: AppButton(
        label: l10n.reportsApply,
        onPressed: () =>
            Navigator.of(context).pop(SheetChoice<ReportSort>(sort)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sort != null && column != null) ...[
            AppSegmented<bool>(
              segments: [
                for (final descending in const [false, true])
                  AppSegment(
                    value: descending,
                    label: sortDirectionText(l10n, column.type, descending),
                  ),
              ],
              selected: sort.descending,
              onChanged: (descending) =>
                  setState(() => _sort = sort.copyWith(descending: descending)),
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
          _row(
            l10n.reportsSortOwn,
            caption: _ownCaption(l10n),
            selected: sort == null,
            onTap: () => setState(() => _sort = null),
          ),
          for (final option in widget.columns)
            _row(
              option.title,
              selected: option.key == sort?.key,
              onTap: () => _pick(option),
            ),
        ],
      ),
    );
  }
}
