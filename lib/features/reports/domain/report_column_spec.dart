import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';

part 'report_column_spec.freezed.dart';
part 'report_column_spec.g.dart';

/// A column a report can show (`columns[]` of the catalog or of one of its groupings,
/// `nizom-docs/api/reports.md`).
@Freezed(toJson: false)
abstract class ReportColumnSpec with _$ReportColumnSpec {
  const factory ReportColumnSpec({
    @JsonKey(fromJson: trimmedString) required String key,
    @JsonKey(fromJson: trimmedString) required String title,
    @JsonKey(fromJson: ReportValueType.parse) required ReportValueType type,

    /// Shown until the person picks the columns.
    @JsonKey(name: 'default', defaultValue: false) required bool byDefault,

    /// Always shown: it says whose row it is.
    @JsonKey(name: 'required', defaultValue: false) required bool always,
    @JsonKey(defaultValue: false) required bool sortable,
  }) = _ReportColumnSpec;

  factory ReportColumnSpec.fromJson(Map<String, dynamic> json) =>
      _$ReportColumnSpecFromJson(json);

  /// The columns of a list of the catalog, the ones without a key left out.
  static List<ReportColumnSpec> listFromJson(Object? value) => [
    for (final item in value as List? ?? const [])
      if (item is Map<String, dynamic>) ReportColumnSpec.fromJson(item),
  ].where((column) => column.key.isNotEmpty).toList();
}
