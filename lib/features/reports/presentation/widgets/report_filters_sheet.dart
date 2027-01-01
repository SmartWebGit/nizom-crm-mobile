import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_filter_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// "Filters" of a report: every filter its catalog has, one under another, applied together with
/// "Show". Gives back the new filters, or nothing when closed. A filter that depends on another
/// (the group on the course) is cleared when that one changes, so no stale group stays picked.
class ReportFiltersSheet extends StatefulWidget {
  const ReportFiltersSheet({
    super.key,
    required this.report,
    required this.filters,
  });

  final ReportDef report;
  final Map<String, Object?> filters;

  static Future<Map<String, Object?>?> show(
    BuildContext context, {
    required ReportDef report,
    required Map<String, Object?> filters,
  }) => showAppSheet<Map<String, Object?>>(
    context,
    builder: (_) => ReportFiltersSheet(report: report, filters: filters),
  );

  @override
  State<ReportFiltersSheet> createState() => _ReportFiltersSheetState();
}

class _ReportFiltersSheetState extends State<ReportFiltersSheet> {
  late Map<String, Object?> _draft = {...widget.filters};

  /// Bumped by "Reset", so the text fields start again empty.
  int _generation = 0;

  void _set(String key, Object? value) =>
      setState(() => _draft = widget.report.changeFilter(_draft, key, value));

  void _reset() => setState(() {
    _draft = widget.report.onlySearch(_draft);
    _generation++;
  });

  bool get _hasInvalidRange {
    for (final filter in widget.report.filters) {
      if (filter.type != ReportFilterType.numberRange) continue;
      final value = _draft[filter.key];
      if (value is! Map) continue;
      final min = looseNum(value['min']);
      final max = looseNum(value['max']);
      if (min != null && max != null && min > max) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetFrame(
      title: l10n.reportsFilters,
      subtitle: widget.report.title,
      footer: AppButton(
        label: l10n.reportsApply,
        onPressed: _hasInvalidRange
            ? null
            : () => Navigator.of(context).pop(_draft),
      ),
      child: Column(
        key: ValueKey(_generation),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final filter in widget.report.filters)
            if (filter != widget.report.search) ...[
              ReportFilterField(
                filter: filter,
                draft: _draft,
                onChanged: (value) => _set(filter.key, value),
              ),
              const SizedBox(height: AppSpacing.s3),
            ],
          AppButton(
            label: l10n.reportsReset,
            variant: AppButtonVariant.text,
            size: AppButtonSize.medium,
            onPressed: _reset,
          ),
        ],
      ),
    );
  }
}
