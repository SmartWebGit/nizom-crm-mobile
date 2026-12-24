import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';

part 'report_template.freezed.dart';
part 'report_template.g.dart';

/// A saved set of filters, columns, grouping and order of one report (`/api/Reports/templates`,
/// `nizom-docs/api/reports.md`): a personal one is seen by its author, a shared one by the branch.
@Freezed(toJson: false)
abstract class ReportTemplate with _$ReportTemplate {
  const ReportTemplate._();

  const factory ReportTemplate({
    required int id,
    @JsonKey(fromJson: trimmedString) required String name,
    @JsonKey(defaultValue: false) required bool isShared,
    @JsonKey(defaultValue: false) required bool canEdit,
    @JsonKey(fromJson: nonEmptyString) String? ownerName,

    /// `null`: the template names no period, the report's own default is taken.
    @JsonKey(fromJson: ReportPeriodPreset.parse)
    ReportPeriodPreset? periodPreset,

    /// Filters, columns, grouping and order, without a period.
    @JsonKey(fromJson: _readSettings) required ReportQuery settings,
  }) = _ReportTemplate;

  factory ReportTemplate.fromJson(Map<String, dynamic> json) =>
      _$ReportTemplateFromJson(json);

  /// What the report is asked for with this template today.
  ReportQuery queryFor(ReportPeriodType type, [DateTime? now]) =>
      periodPreset?.applyTo(settings, type, now) ?? settings;
}

ReportQuery _readSettings(Object? value) =>
    ReportQuery.fromRequest(jsonObject(value));

/// What the form of a template gives: a new one, or the new state of the one being changed.
@Freezed(fromJson: false, toJson: false)
abstract class ReportTemplateDraft with _$ReportTemplateDraft {
  const ReportTemplateDraft._();

  const factory ReportTemplateDraft({
    required String name,
    required bool isShared,
    required ReportPeriodPreset? periodPreset,
    required ReportQuery settings,
  }) = _ReportTemplateDraft;

  Map<String, Object?> toRequest({required String reportKey, int? centerId}) =>
      {
        'centerId': centerId,
        'reportKey': reportKey,
        'name': name.trim(),
        'isShared': isShared,
        'periodPreset': periodPreset?.name,
        'settings': settings.toSettings(),
      };
}
