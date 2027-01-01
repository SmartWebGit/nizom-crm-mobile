import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// The frame of every bottom sheet opened with [showAppSheet], so all of them have the same
/// margins and behave the same with the keyboard and on a small phone:
/// - the header ([AppSheetHeader] from [title] and [subtitle], or a custom [header]) stays on top;
/// - the [child] scrolls when it does not fit;
/// - an optional [footer] (the main button) stays at the bottom, above the keyboard;
/// - the system bars and the keyboard never cover anything.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({
    super.key,
    this.title,
    this.subtitle,
    this.header,
    required this.child,
    this.footer,
    this.gap = AppSpacing.s4,
  }) : assert(
         (title == null) != (header == null),
         'Give either a title (the standard header) or a custom header.',
       );

  final String? title;
  final String? subtitle;

  /// Replaces the standard header (e.g. a student's name between "‹" and "›").
  final Widget? header;

  final Widget child;

  /// Stays under the scrolling part: a save button, a pair of buttons.
  final Widget? footer;

  /// The space between the header and [child].
  final double gap;

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    final bottomInset = math.max(
      MediaQuery.viewInsetsOf(context).bottom,
      MediaQuery.paddingOf(context).bottom,
    );
    return SafeArea(
      bottom: false,
      child: MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                child:
                    header ?? AppSheetHeader(title: title!, subtitle: subtitle),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    gap,
                    AppSpacing.s4,
                    AppSpacing.s4,
                  ),
                  child: child,
                ),
              ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    0,
                    AppSpacing.s4,
                    AppSpacing.s4,
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
