import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';

/// A phone of an application under its label ("Phone", "Parent's phone") with the call button.
class CandidatePhoneLine extends StatelessWidget {
  const CandidatePhoneLine({
    super.key,
    required this.label,
    required this.phone,
  });

  final String label;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InfoItem(label: label, value: formatPhone(phone)),
        ),
        const SizedBox(width: AppSpacing.s2),
        PhoneCallButton(phone: phone),
      ],
    );
  }
}
