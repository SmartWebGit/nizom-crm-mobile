import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_icon_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_info_row.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// One line of [PersonFactsCard]: an icon, a caption and the value (`null` reads "Not set").
typedef PersonFact = ({IconData icon, String label, String? value});

/// What a person is at the center, one fact per line with its icon (the branch, the years of work,
/// the login, the groups).
class PersonFactsCard extends StatelessWidget {
  const PersonFactsCard({super.key, required this.facts, this.framed = true});

  final List<PersonFact> facts;

  /// `false` where the surface is already a card (the panel under folder tabs).
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, fact) in facts.indexed) ...[
          if (index > 0) const Divider(height: AppSpacing.s4h),
          Row(
            children: [
              ProfileIconTile(icon: fact.icon),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: ProfileInfoRow(
                  label: fact.label,
                  value: fact.value,
                  fieldKind: ProfileFieldKind.address,
                ),
              ),
            ],
          ),
        ],
      ],
    );
    return framed
        ? AppCard(padding: const EdgeInsets.all(AppSpacing.s3), child: content)
        : content;
  }
}
