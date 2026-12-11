import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/candidate_caption.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One application: the person, what they want, the status and the day it came, and the phone to
/// ring them. A tap opens the application with its status.
class CandidateRow extends StatelessWidget {
  const CandidateRow({super.key, required this.candidate, this.onTap});

  final Candidate candidate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final caption = candidateCaption(l10n, candidate);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppTile.custom(
      onTap: onTap,
      child: Row(
        children: [
          InitialsAvatar(name: candidate.fullName, id: candidate.id),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  candidate.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                if (caption.isNotEmpty)
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                const SizedBox(height: AppSpacing.s1),
                Wrap(
                  spacing: AppSpacing.s2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(
                      label: candidate.status.label(l10n),
                      tone: candidate.status.tone,
                    ),
                    Text(
                      formatDayGroup(l10n, candidate.createdAt),
                      style: muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          PhoneCallButton(
            phone: candidate.phoneNumber ?? candidate.parentPhoneNumber,
          ),
        ],
      ),
    );
  }
}
