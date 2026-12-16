import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_slot.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A classroom's day from 08:00 to 22:00: each stretch with its start on the left, the group in
/// the room with a "Taken" badge or "Free", and until when.
class ClassroomDaySlots extends StatelessWidget {
  const ClassroomDaySlots({super.key, required this.slots});

  final List<ClassroomSlot> slots;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final slot in slots)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
            child: LessonRow(
              time: slot.start,
              title: slot.isAvailable
                  ? l10n.classroomsFree
                  : slot.occupiedBy ?? l10n.classroomsTaken,
              subtitle: l10n.classroomsUntil(slot.end),
              badge: slot.isAvailable
                  ? null
                  : StatusBadge(
                      label: l10n.classroomsTaken,
                      tone: StatusTone.info,
                    ),
              showChevron: false,
            ),
          ),
      ],
    );
  }
}
