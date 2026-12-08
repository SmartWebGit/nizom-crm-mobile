import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_background.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_logo.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/language_choice_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// The first screen on a new phone, before the login: which language the app speaks. A tap on a
/// language redraws the screen in it at once (nothing is saved yet); "Continue" saves it and the
/// router moves on to the login by itself. Later the language is changed in the profile.
class LanguageChoiceScreen extends ConsumerWidget {
  const LanguageChoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);
    final controller = ref.read(localeProvider.notifier);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return AuthBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s3,
              AppSpacing.screenH,
              AppSpacing.s5,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AuthLayout.formMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: AuthLayout.logoTopGap(screenHeight)),
                    const Center(child: AuthLogo()),
                    SizedBox(height: AuthLayout.formTopGap(screenHeight)),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.languageChoiceTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      l10n.languageChoiceHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    for (final option in LanguageOption.all) ...[
                      LanguageChoiceTile(
                        option: option,
                        selected: option.code == locale.languageCode,
                        onTap: () => controller.preview(Locale(option.code)),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                    ],
                    const SizedBox(height: AppSpacing.s4),
                    AppButton(
                      label: l10n.languageChoiceContinue,
                      onPressed: () => controller.setLocale(locale),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
