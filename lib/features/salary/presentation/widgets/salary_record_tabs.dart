import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_calculation_tab.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_groups_tab.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_history_tab.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

enum _RecordTab { calculation, groups, history }

/// The parts of the web's payslip window as folder tabs: "Расчёт", "Группы · 3" of a teacher and
/// "История" once something has happened.
class SalaryRecordTabs extends StatefulWidget {
  const SalaryRecordTabs({super.key, required this.record});

  final PayrollRecord record;

  @override
  State<SalaryRecordTabs> createState() => _SalaryRecordTabsState();
}

class _SalaryRecordTabsState extends State<SalaryRecordTabs> {
  _RecordTab _tab = _RecordTab.calculation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final record = widget.record;
    final groups = record.groups.length;
    final tabs = [
      FolderTab(
        value: _RecordTab.calculation,
        label: l10n.salaryTabCalculation,
      ),
      if (record.isMentor)
        FolderTab(
          value: _RecordTab.groups,
          label: groups == 0
              ? l10n.salaryTabGroups
              : '${l10n.salaryTabGroups} · $groups',
        ),
      if (record.events.isNotEmpty)
        FolderTab(value: _RecordTab.history, label: l10n.salaryHistoryTitle),
    ];
    // A reload may take the open tab away.
    final selected = tabs.any((tab) => tab.value == _tab)
        ? _tab
        : _RecordTab.calculation;
    return FolderTabs<_RecordTab>(
      tabs: tabs,
      selected: selected,
      onChanged: (tab) => setState(() => _tab = tab),
      child: switch (selected) {
        _RecordTab.calculation => SalaryCalculationTab(record: record),
        _RecordTab.groups => SalaryGroupsTab(record: record),
        _RecordTab.history => SalaryHistoryTab(events: record.events),
      },
    );
  }
}
