import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'report_sort.freezed.dart';

/// By which column the rows of a report go and which way (`sort` of `/run`,
/// `nizom-docs/api/reports.md`).
@Freezed(fromJson: false, toJson: false)
abstract class ReportSort with _$ReportSort {
  const ReportSort._();

  const factory ReportSort(String key, {@Default(false) bool descending}) =
      _ReportSort;

  /// `{ key, direction }`; `null` when it names no column.
  static ReportSort? fromJson(Object? value) {
    final json = jsonObject(value);
    final key = nonEmptyString(json?['key']);
    return key == null
        ? null
        : ReportSort(key, descending: json?['direction'] == 'desc');
  }

  Map<String, Object?> toJson() => {
    'key': key,
    'direction': descending ? 'desc' : 'asc',
  };
}
