import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/desk/domain/staff_birthday.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Colleagues' birthdays of the coming week, today's first, with the phone beside them: a reason to
/// ring and say a kind word. None draws nothing, and neither does a failed load: nobody misses
/// anything they had to do.
class DeskBirthdaysBlock extends ConsumerWidget {
  const DeskBirthdaysBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final people = ref.watch(deskBirthdaysProvider).value;
    if (people == null || people.isEmpty) return const SizedBox.shrink();
    final today = dushanbeNow();
    return DeskSection(
      title: l10n.deskBirthdaysTitle,
      child: DeskPreviewList(
        showAllLabel: l10n.deskShowAllAbsent,
        rows: [for (final person in people) _row(context, person, today)],
      ),
    );
  }

  Widget _row(BuildContext context, StaffBirthday person, DateTime today) {
    final l10n = context.l10n;
    final day = person.nextOn(today);
    final isToday = day != null && isDushanbeToday(day);
    return AppTile(
      key: ValueKey(person.userId),
      leading: UserAvatar(
        name: person.fullName,
        imageUrl: person.imageUrl,
        id: person.userId,
      ),
      title: person.fullName,
      subtitle: [
        ?person.role?.label(l10n),
        if (day != null && !isToday) formatDayMonthShort(l10n, day),
      ].join(' · '),
      state: isToday ? TileState.selected : TileState.normal,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isToday)
            StatusBadge(
              label: l10n.dateToday,
              tone: AppTone.info,
              icon: LucideIcons.cake,
            ),
          if (person.phoneNumber != null) ...[
            const SizedBox(width: AppSpacing.s2),
            PhoneCallButton(phone: person.phoneNumber),
          ],
        ],
      ),
    );
  }
}
