import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One "icon + text" fact on a [HeroCard] (teacher, room).
class HeroMeta {
  const HeroMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

/// The one big solid card of a home screen: the next lesson ("in 40 min", room, teacher). Flat
/// `primaryFill` background, white text, a faint watermark icon in the corner. No gradient.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.title,
    this.pills = const [],
    this.meta = const [],
    this.watermark = Icons.school_outlined,
    this.onTap,
  });

  final String title;

  /// Short facts above the title ("Today · 14:00–15:30", "in 40 min").
  final List<String> pills;
  final List<HeroMeta> meta;
  final IconData watermark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onFill = theme.colorScheme.onPrimary;

    return Material(
      color: context.appColors.primaryFill,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned(
              right: -14,
              bottom: -22,
              child: ExcludeSemantics(
                child: Icon(
                  watermark,
                  size: 132,
                  color: onFill.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pills.isNotEmpty)
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s2,
                        children: [
                          for (final pill in pills)
                            _Pill(text: pill, color: onFill),
                        ],
                      ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: onFill,
                      ),
                    ),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: AppSpacing.s4,
                        runSpacing: 6,
                        children: [
                          for (final item in meta)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(item.icon, size: 16, color: onFill),
                                const SizedBox(width: 6),
                                Text(
                                  item.text,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: onFill,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        // Darkens the fill a bit; stays readable on both the light and the dark primary fill.
        color: Colors.black.withValues(alpha: 0.2),
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
