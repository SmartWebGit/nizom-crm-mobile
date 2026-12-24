import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_column_spec.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// "Columns" (web `ReportColumnPicker`): which figures every row of the report shows, a switch
/// each; the required ones stay on. Closes with the picked keys in the catalog's order, `null`
/// inside for the report's own set.
class ReportColumnsSheet extends StatefulWidget {
  const ReportColumnsSheet({
    super.key,
    required this.columns,
    required this.value,
  });

  final List<ReportColumnSpec> columns;
  final List<String>? value;

  static Future<SheetChoice<List<String>>?> show(
    BuildContext context, {
    required List<ReportColumnSpec> columns,
    required List<String>? value,
  }) => showAppSheet<SheetChoice<List<String>>>(
    context,
    builder: (_) => ReportColumnsSheet(columns: columns, value: value),
  );

  @override
  State<ReportColumnsSheet> createState() => _ReportColumnsSheetState();
}

class _ReportColumnsSheetState extends State<ReportColumnsSheet> {
  late Set<String> _picked;

  Set<String> get _own => _where((column) => column.byDefault);

  /// The keys of the columns that pass [test], the required ones among them always.
  Set<String> _where(bool Function(ReportColumnSpec column) test) => {
    for (final column in widget.columns)
      if (column.always || test(column)) column.key,
  };

  @override
  void initState() {
    super.initState();
    final value = widget.value;
    _picked = value == null
        ? _own
        : _where((column) => value.contains(column.key));
  }

  void _toggle(ReportColumnSpec column) => setState(
    () => _picked = _where(
      (other) => _picked.contains(other.key) != (other.key == column.key),
    ),
  );

  void _done() {
    final own = _own;
    final keys = [
      for (final column in widget.columns)
        if (_picked.contains(column.key)) column.key,
    ];
    Navigator.of(context).pop(
      SheetChoice<List<String>>(
        keys.length == own.length && own.containsAll(keys) ? null : keys,
      ),
    );
  }

  Widget _textKey(String label, Set<String> Function() keys) => AppButton(
    label: label,
    variant: AppButtonVariant.text,
    size: AppButtonSize.small,
    expanded: false,
    onPressed: () => setState(() => _picked = keys()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetFrame(
      title: l10n.reportsColumns,
      footer: AppButton(label: l10n.reportsApply, onPressed: _done),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppFormHint(l10n.reportsColumnsHint),
          Wrap(
            spacing: AppSpacing.s2,
            children: [
              _textKey(l10n.reportsColumnsAll, () => _where((_) => true)),
              _textKey(l10n.reportsColumnsNone, () => _where((_) => false)),
              _textKey(l10n.reportsColumnsDefault, () => _own),
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          for (final column in widget.columns)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
              child: AppTile(
                title: column.title,
                titleMaxLines: 2,
                subtitle: column.always ? l10n.reportsColumnRequired : null,
                showChevron: false,
                trailing: column.always
                    ? Icon(
                        LucideIcons.lock,
                        size: 18,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )
                    : AppSwitch(
                        value: _picked.contains(column.key),
                        onChanged: (_) => _toggle(column),
                      ),
                onTap: column.always ? null : () => _toggle(column),
              ),
            ),
        ],
      ),
    );
  }
}
