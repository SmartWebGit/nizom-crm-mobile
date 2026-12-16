import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A soft strip with an icon and a sentence in the colour of [tone]: a warning about balance, a hint
/// that "all branches" are picked. Not pressable.
class SmsNote extends StatelessWidget {
  const SmsNote({
    super.key,
    required this.icon,
    required this.text,
    this.tone = AppTone.warning,
  });

  final IconData icon;
  final String text;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final soft = context.appColors.soft(tone);
    return Container(
      decoration: BoxDecoration(
        color: soft.background,
        borderRadius: AppRadius.mdBorder,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: soft.foreground),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: soft.foreground),
            ),
          ),
        ],
      ),
    );
  }
}
