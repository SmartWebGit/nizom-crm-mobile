import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/providers/password_reset_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_background.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_code_step.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_header.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_new_password_step.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/forgot_username_step.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_step_switcher.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// "Forgot password": one screen, three steps (login → SMS code → new password). The step lives in
/// [PasswordResetController]; back goes one step back, and from the first step closes the screen.
///
/// After a successful reset it closes with the login as its result, so the login screen can fill
/// it in, and a snackbar tells the person to sign in with the new password.
class ForgotPasswordScreen extends ConsumerWidget {
  const ForgotPasswordScreen({super.key, this.initialUsername = ''});

  /// What was typed on the login screen.
  final String initialUsername;

  /// Closes the screen. Opened without a screen under it (a link), there is nothing to pop to.
  void _leave(BuildContext context, {String? username}) {
    if (context.canPop()) {
      context.pop(username);
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _onPasswordChanged(BuildContext context, WidgetRef ref) {
    final message = context.l10n.forgotSuccess;
    final messenger = ScaffoldMessenger.of(context);
    final username = ref.read(passwordResetControllerProvider).username;
    _leave(context, username: username);
    messenger.showSuccess(message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(passwordResetControllerProvider);
    final controller = ref.read(passwordResetControllerProvider.notifier);
    final onFirstStep = state.step == PasswordResetStep.username;

    return PopScope(
      // The system back button goes one step back; only on the first step it closes the screen.
      canPop: onFirstStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: AuthBackground(
        child: Scaffold(
          // The background paints the screen, as on the login screen.
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            leadingWidth: AppBackButton.width,
            // Not `AppBackButton`: opened from a link there is no screen under this one, and the
            // tile still has to lead back to the login.
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.screenH,
              ),
              child: Center(
                child: AppIconButton(
                  icon: LucideIcons.chevronLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onFirstStep
                      ? () => _leave(context)
                      : controller.back,
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AuthLayout.formMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ForgotHeader(
                        step: state.step.index + 1,
                        total: PasswordResetStep.values.length,
                      ),
                      AppCard(
                        child: AppStepSwitcher(
                          stepIndex: state.step.index,
                          child: KeyedSubtree(
                            key: ValueKey(state.step),
                            child: switch (state.step) {
                              PasswordResetStep.username => ForgotUsernameStep(
                                initialUsername: state.username.isEmpty
                                    ? initialUsername
                                    : state.username,
                                onBackToLogin: () => _leave(context),
                              ),
                              PasswordResetStep.code => const ForgotCodeStep(),
                              PasswordResetStep.newPassword =>
                                ForgotNewPasswordStep(
                                  onPasswordChanged: () =>
                                      _onPasswordChanged(context, ref),
                                ),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
