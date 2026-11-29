import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';

/// The frame of every profile sheet: the title with "×", the same margins, one scroll, and room for
/// the keyboard.
class ProfileSheetFrame extends StatelessWidget {
  const ProfileSheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            0,
            AppSpacing.s4,
            AppSpacing.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHeader(title: title, subtitle: subtitle),
              const SizedBox(height: AppSpacing.s4),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
