import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// What a [JournalGridLabelCell] is.
enum JournalGridLabelKind {
  /// A student's name, left aligned, up to two lines.
  name,

  /// A number (the month's total of a student), centered.
  total,

  /// A column caption above the numbers, centered and muted.
  caption,
}

/// A text cell of the month table: a name, a total or a column caption.
class JournalGridLabelCell extends StatelessWidget {
  const JournalGridLabelCell({
    super.key,
    required this.text,
    required this.width,
    required this.kind,
  });

  final String text;
  final double width;
  final JournalGridLabelKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final style = switch (kind) {
      JournalGridLabelKind.name => theme.textTheme.titleSmall,
      JournalGridLabelKind.total => theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      JournalGridLabelKind.caption => theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    };
    final left = kind == JournalGridLabelKind.name;

    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
        child: Align(
          alignment: left ? Alignment.centerLeft : Alignment.center,
          child: Text(
            text,
            maxLines: left ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            textAlign: left ? TextAlign.start : TextAlign.center,
            style: style,
          ),
        ),
      ),
    );
  }
}
