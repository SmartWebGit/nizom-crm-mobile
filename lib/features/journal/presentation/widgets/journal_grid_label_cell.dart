import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';

/// What a [JournalGridLabelCell] is.
enum JournalGridLabelKind {
  /// A student: the avatar, the first word of the name bold and the rest muted under it.
  name,

  /// A number (the month's total of a student), centered on the tinted total column.
  total,

  /// A column caption in capitals, muted.
  caption,

  /// A few words in two lines, muted: the title of the rows under it.
  note,
}

/// A text cell of the month table: a student, a total or a column caption.
class JournalGridLabelCell extends StatelessWidget {
  const JournalGridLabelCell({
    super.key,
    required this.text,
    required this.width,
    required this.kind,
    this.studentId = 0,
    this.alert = false,
  });

  final String text;
  final double width;
  final JournalGridLabelKind kind;

  /// Picks the color of the avatar. Never shown.
  final int studentId;

  /// The number in red (a low attendance).
  final bool alert;

  static const double _avatar = 24;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    switch (kind) {
      case JournalGridLabelKind.name:
        final words = text.trim().split(RegExp(r'\s+'));
        final rest = words.skip(1).join(' ');
        return SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
            child: Semantics(
              label: text,
              excludeSemantics: true,
              child: Row(
                children: [
                  InitialsAvatar(name: text, id: studentId, size: _avatar),
                  const SizedBox(width: AppSpacing.s1h),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          words.first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (rest.isNotEmpty)
                          Text(
                            rest,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      case JournalGridLabelKind.note:
        return SizedBox(
          width: width,
          height: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        );
      case JournalGridLabelKind.total:
      case JournalGridLabelKind.caption:
        final total = kind == JournalGridLabelKind.total;
        return ColoredBox(
          color: total ? colors.secondaryFill : Colors.transparent,
          child: SizedBox(
            width: width,
            height: double.infinity,
            child: Center(
              child: Text(
                total ? text : text.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: total
                    ? theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: alert ? colors.errorText : scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                    : theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0,
                      ),
              ),
            ),
          ),
        );
    }
  }
}
