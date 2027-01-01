import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_value_format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One point of "Needs attention": what is wrong, how many of them and, where there is one, the sum.
/// The critical ones are red. A tap opens the report with the same rows.
class ReportAttentionRow extends StatelessWidget {
  const ReportAttentionRow({super.key, required this.item});

  final AttentionItem item;

  @override
  Widget build(BuildContext context) {
    final link = item.link;
    final formattedValue = item.value == null
        ? null
        : formatReportValue(context.l10n, item.valueType, item.value);
    final subtitle = formattedValue == null || formattedValue == '${item.count}'
        ? null
        : formattedValue;
    return AppTile(
      state: item.critical ? TileState.problem : TileState.attention,
      title: item.title,
      titleMaxLines: 2,
      subtitle: subtitle,
      trailing: StatusBadge(
        label: '${item.count}',
        tone: item.critical ? AppTone.error : AppTone.warning,
      ),
      showChevron: link != null,
      onTap: link == null
          ? null
          : () => context.push(AppRoutes.report(link.reportKey), extra: link),
    );
  }
}
