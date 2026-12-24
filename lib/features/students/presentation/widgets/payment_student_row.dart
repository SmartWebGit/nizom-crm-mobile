import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// A student found for a payment: the phone and the groups tell namesakes apart, on the right what
/// the wallet already holds.
class PaymentStudentRow extends StatelessWidget {
  const PaymentStudentRow({
    super.key,
    required this.student,
    required this.onTap,
  });

  final StudentListItem student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final phone = student.phone;
    final balance = student.walletBalance ?? 0;
    final about = [
      if (phone != null) formatPhone(phone),
      for (final group in student.groups) group.name,
    ].join(' · ');
    return AppTile(
      title: student.fullName,
      subtitle: about.isEmpty ? null : about,
      leading: UserAvatar(
        name: student.fullName,
        imageUrl: student.imageUrl,
        id: student.id,
      ),
      trailing: balance > 0
          ? Text(
              formatTjs(balance),
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: context.appColors.successText),
            )
          : null,
      showChevron: true,
      onTap: onTap,
    );
  }
}
