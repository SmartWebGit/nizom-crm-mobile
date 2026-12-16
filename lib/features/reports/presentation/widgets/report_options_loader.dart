import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';

/// The values of a list filter: its ready [ReportFilterSpec.options], or those of
/// `/options/{source}` with the values of the filters it depends on, taken from [draft]. [builder]
/// gets `null` while they load and `failed` when they could not be loaded.
class ReportOptionsLoader extends ConsumerWidget {
  const ReportOptionsLoader({
    super.key,
    required this.filter,
    required this.draft,
    required this.builder,
  });

  final ReportFilterSpec filter;
  final Map<String, Object?> draft;
  final Widget Function(List<ReportOption>? options, bool failed) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = filter.source;
    if (source == null) return builder(filter.options, false);
    final value = ref.watch(
      reportOptionsProvider(
        reportOptionsArgs(source, {
          for (final key in filter.dependsOn) key: draft[key],
        }),
      ),
    );
    return builder(value.value, value.hasError && !value.hasValue);
  }
}
