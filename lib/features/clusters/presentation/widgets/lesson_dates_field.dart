import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';

/// "Lesson dates" in a subgroup's form: how many days are picked and the first of them; a tap opens
/// the calendar. Days from tomorrow on (Dushanbe), up to two years ahead: the server changes
/// nothing earlier (`nizom-docs/api/clusters.md` §3).
class LessonDatesField extends StatelessWidget {
  const LessonDatesField({
    super.key,
    required this.value,
    required this.onChanged,
    this.missing = false,
    this.enabled = true,
  });

  final Set<DateTime> value;
  final ValueChanged<Set<DateTime>> onChanged;

  /// The form was sent without a date.
  final bool missing;
  final bool enabled;

  static const _yearsAhead = 2;

  Future<void> _open(BuildContext context) async {
    final today = parseDate(dushanbeToday())!;
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final picked = await LessonDatesSheet.show(
      context,
      initial: value,
      first: tomorrow,
      last: DateTime(today.year + _yearsAhead, 12, 31),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sorted = value.toList()..sort();
    return AppPickerField(
      label: l10n.clustersSubgroupDates,
      icon: LucideIcons.calendarDays,
      hint: l10n.clustersSubgroupDatesNone,
      text: sorted.isEmpty
          ? null
          : '${l10n.clustersSubgroupDatesCount(sorted.length)} · '
                '${formatDate(sorted.first)} – ${formatDate(sorted.last)}',
      errorText: missing && value.isEmpty
          ? l10n.clustersSubgroupDatesMissing
          : null,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}
