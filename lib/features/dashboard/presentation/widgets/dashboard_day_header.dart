import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_stepper_header.dart';

/// "‹ Today ›" over a dashboard screen of one day: "Today", "Yesterday" or the date, a day back
/// and a day forward (not past today where the [day] does not allow it).
class DashboardDayHeader extends ConsumerWidget {
  const DashboardDayHeader({super.key, required this.day});

  final NotifierProvider<DashboardDayController, DateTime> day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(day);
    final controller = ref.read(day.notifier);
    return FinanceStepperHeader(
      label: formatDayGroup(context.l10n, date),
      onBack: () => controller.shift(-1),
      onForward: () => controller.shift(1),
      canGoForward: controller.canGoForward,
    );
  }
}
