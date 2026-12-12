import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/activation_preview.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The question before a group starts when payments count from an earlier day: do the students
/// added before the start pay the first period in full, or only for the lessons left. Each answer
/// shows its amount at the course price and the days it covers.
class GroupFirstPeriodChoice extends StatelessWidget {
  const GroupFirstPeriodChoice({
    super.key,
    required this.preview,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final ActivationPreview preview;
  final FirstPeriod? value;
  final ValueChanged<FirstPeriod> onChanged;
  final bool enabled;

  /// "100 TJS for 01.12 – 31.12": a period runs to the day before the next one starts. Empty
  /// when the server left a part out.
  static String _amount(
    BuildContext context,
    num? sum,
    DateTime? from,
    DateTime? nextStart,
  ) {
    if (sum == null || from == null || nextStart == null) return '';
    final to = nextStart.subtract(const Duration(days: 1));
    return context.l10n.groupFirstPeriodAmount(
      formatTjs(sum),
      formatDate(from),
      formatDate(to),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = preview.billingStartDate;
    final today = preview.activationDate;
    final fullPrice = preview.fullPrice;
    final lessonsAmount = preview.lessonsAmount;
    final left = preview.lessonsLeft;
    final total = preview.lessonsTotal;

    // The full period runs from the billing start for the same length as the lessons' one.
    final fullNextStart = preview.lessonsPeriodEnd;
    final lessonsSubtitle = [
      _amount(
        context,
        lessonsAmount,
        preview.lessonsPeriodStart,
        fullNextStart,
      ),
      if (left != null && total != null)
        l10n.groupFirstPeriodLessonsCount(left, total),
    ].where((part) => part.isNotEmpty).join(', ');

    Widget option(FirstPeriod period, String title, String subtitle) {
      final selected = value == period;
      return AppTile(
        title: title,
        subtitle: subtitle.isEmpty ? null : subtitle,
        state: selected ? TileState.selected : TileState.normal,
        showChevron: false,
        trailing: selected
            ? Icon(
                LucideIcons.check,
                size: 22,
                color: context.appColors.primaryText,
              )
            : null,
        onTap: enabled ? () => onChanged(period) : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (start != null && today != null)
          Text(
            l10n.groupFirstPeriodQuestion(formatDate(start), formatDate(today)),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        const SizedBox(height: AppSpacing.s3),
        option(
          FirstPeriod.full,
          l10n.groupFirstPeriodFull,
          _amount(context, fullPrice, start, fullNextStart),
        ),
        const SizedBox(height: AppSpacing.s2),
        option(
          FirstPeriod.lessons,
          l10n.groupFirstPeriodLessons,
          lessonsSubtitle,
        ),
      ],
    );
  }
}
