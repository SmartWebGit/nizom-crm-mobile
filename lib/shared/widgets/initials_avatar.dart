import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Initials on a soft rounded square (radius 10). The pair of colors is picked by [id], so a person
/// has the same color on every screen (DESIGN.md, "Аватары инициалов"). [size] 34 in a row, 56 in
/// a header.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    required this.id,
    this.size = AppSizes.avatar,
  });

  final String name;

  /// Any stable number of the person (student or user id). Never shown.
  final int id;
  final double size;

  /// Up to two capital letters: first letters of the first two words.
  static String initialsOf(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    return words.map((word) => word.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final pair = context.appColors.avatar(id);
    final textTheme = Theme.of(context).textTheme;
    final style =
        (size >= AppSizes.avatarLarge
                ? textTheme.headlineSmall
                : textTheme.bodySmall)
            ?.copyWith(color: pair.foreground, fontWeight: FontWeight.w800);
    final radius = size >= AppSizes.avatarLarge
        ? AppRadius.lgBorder
        : AppRadius.avatarBorder;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: pair.background, borderRadius: radius),
        child: Text(initialsOf(name), style: style, maxLines: 1),
      ),
    );
  }
}
