import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_rules.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_period_preset_text.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// "Period" of a report, by the kind its catalog names: days «from — to» with quick picks, one
/// month, or months «from — to». Gives back the query with the new period, or nothing when closed.
class ReportPeriodSheet extends StatefulWidget {
  const ReportPeriodSheet({super.key, required this.spec, required this.query});

  final ReportPeriodSpec spec;
  final ReportQuery query;

  static Future<ReportQuery?> show(
    BuildContext context, {
    required ReportPeriodSpec spec,
    required ReportQuery query,
  }) => showAppSheet<ReportQuery>(
    context,
    builder: (_) => ReportPeriodSheet(spec: spec, query: query),
  );

  @override
  State<ReportPeriodSheet> createState() => _ReportPeriodSheetState();
}

class _ReportPeriodSheetState extends State<ReportPeriodSheet> {
  late ReportQuery _draft = _withDefaults(widget.query);

  /// An unset period is the server's default, this month: shown as such.
  ReportQuery _withDefaults(ReportQuery query) => query.hasPeriod
      ? query
      : ReportPeriodPreset.thisMonth.applyTo(query, widget.spec.type);

  /// The quick picks above the calendar: days, or whole months.
  List<ReportPeriodPreset> get _presets =>
      widget.spec.type == ReportPeriodType.range
      ? ReportPeriodPreset.values
      : ReportPeriodPreset.forTemplate(widget.spec.type);

  String? _error(AppLocalizations l10n) =>
      switch (reportPeriodError(widget.spec, _draft)) {
        ReportPeriodError.startAfterEnd => l10n.reportsFromAfterTo,
        ReportPeriodError.tooLong => l10n.reportsPeriodTooLong,
        null => null,
      };

  /// The quick pick the draft is now, if any.
  ReportPeriodPreset? get _preset => _presets
      .where((preset) => preset.applyTo(_draft, widget.spec.type) == _draft)
      .firstOrNull;

  List<AppSelectOption<DateTime>> _months(AppLocalizations l10n) => [
    for (final month in reportMonthChoices())
      AppSelectOption(
        value: month,
        label: formatMonthYear(l10n, month.month, month.year),
      ),
  ];

  List<Widget> _range(AppLocalizations l10n, String? error) => [
    AppDateRangeField(
      label: l10n.dateRangeDays,
      from: _draft.from,
      to: _draft.to,
      errorText: error,
      onChanged: (from, to) =>
          setState(() => _draft = _draft.withPeriod(from: from, to: to)),
    ),
  ];

  List<Widget> _monthRange(AppLocalizations l10n, String? error) => [
    AppSelect<DateTime>(
      label: l10n.reportsFromMonth,
      options: _months(l10n),
      value: _draft.fromMonth,
      onChanged: (month) => setState(
        () => _draft = _draft.withPeriod(
          fromMonth: month,
          toMonth: _draft.toMonth,
        ),
      ),
    ),
    const SizedBox(height: AppSpacing.s3),
    AppSelect<DateTime>(
      label: l10n.reportsToMonth,
      options: _months(l10n),
      value: _draft.toMonth,
      errorText: error,
      onChanged: (month) => setState(
        () => _draft = _draft.withPeriod(
          fromMonth: _draft.fromMonth,
          toMonth: month,
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error(l10n);

    return AppSheetFrame(
      title: l10n.periodTitle,
      footer: AppButton(
        label: l10n.reportsApply,
        onPressed: error == null
            ? () => Navigator.of(context).pop(_draft)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppChoiceChips<ReportPeriodPreset?>(
            label: l10n.reportsQuickPeriod,
            options: [
              for (final preset in _presets)
                AppSelectOption(value: preset, label: preset.label(l10n)),
            ],
            value: _preset,
            onChanged: (preset) => setState(
              () =>
                  _draft = preset?.applyTo(_draft, widget.spec.type) ?? _draft,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          ...switch (widget.spec.type) {
            ReportPeriodType.range => _range(l10n, error),
            ReportPeriodType.months => _monthRange(l10n, error),
            ReportPeriodType.month => [
              AppSelect<DateTime>(
                label: l10n.reportsMonth,
                options: _months(l10n),
                value: _draft.month,
                onChanged: (month) =>
                    setState(() => _draft = _draft.withPeriod(month: month)),
              ),
            ],
            ReportPeriodType.none => const [],
          },
        ],
      ),
    );
  }
}
