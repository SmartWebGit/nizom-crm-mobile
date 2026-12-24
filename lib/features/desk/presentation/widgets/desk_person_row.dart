import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/students/presentation/person_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

/// A person to act on from the staff home (a debtor, an absent student, a payment coming up): the
/// avatar, the name and why they are here, a sum on the right and the phone. A tap opens the
/// student's card, a long press what can be done at once ([showPersonMenu]): take the money, write.
class DeskPersonRow extends ConsumerWidget {
  const DeskPersonRow({
    super.key,
    required this.id,
    required this.name,
    required this.caption,
    this.amount,
    this.phone,
    this.alert = false,
    this.onTap,
  });

  /// The student; never shown.
  final int id;
  final String name;
  final String caption;

  /// A sum already formatted (`350 TJS`), red with [alert].
  final String? amount;
  final String? phone;

  /// Overdue or missed lessons in a row: a "problem" row.
  final bool alert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final sum = amount;
    return AppTile.custom(
      onTap: onTap,
      onLongPress: id > 0
          ? () => showPersonMenu(
              context,
              ref,
              studentId: id,
              name: name,
              phone: phone,
            )
          : null,
      state: alert ? TileState.problem : TileState.normal,
      child: Row(
        children: [
          InitialsAvatar(name: name, id: id),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: alert
                        ? colors.errorText
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (sum != null) ...[
            const SizedBox(width: AppSpacing.s2),
            Text(
              sum,
              style: theme.textTheme.titleSmall?.copyWith(
                color: alert ? colors.errorText : theme.colorScheme.onSurface,
              ),
            ),
          ],
          if (phone != null) ...[
            const SizedBox(width: AppSpacing.s2),
            PhoneCallButton(phone: phone),
          ],
        ],
      ),
    );
  }
}
