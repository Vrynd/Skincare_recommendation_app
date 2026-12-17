import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_text_field.dart';
import 'package:recommendation_app/features/auth/presentation/utils/auth_validator.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_remember.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_social_button.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_social_divider.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_error_box.dart';
import 'package:go_router/go_router.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';

class LoginForm extends StatelessWidget with AuthValidator {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMeValue;
  final ValueChanged<bool> onRememberMeChanged;
  final VoidCallback onForgotPasswordTap;
  final VoidCallback onLoginTap;
  final bool isLoading;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.rememberMeValue,
    required this.onRememberMeChanged,
    required this.onForgotPasswordTap,
    required this.onLoginTap,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n.auth;
    final errorMessage = context.watch<AuthProvider>().errorMessage;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: emailController,
            label: l10n.emailLabel,
            hintText: l10n.emailHint,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: HugeIcons.strokeRoundedMail01,
            validator: (value) => validateEmail(value, strings: l10n),
          ),
          AppSpacing.v20,
          AppTextField(
            controller: passwordController,
            label: l10n.passwordLabel,
            hintText: l10n.passwordHint,
            isPassword: true,
            prefixIcon: HugeIcons.strokeRoundedLockKey,
            validator: (value) => validatePassword(value, strings: l10n),
          ),
          AppSpacing.v24,
          AuthRemember(
            rememberMeValue: rememberMeValue,
            onRememberMeChanged: onRememberMeChanged,
            onForgotPasswordTap: onForgotPasswordTap,
          ),
          if (errorMessage != null) ...[
            AppSpacing.v20,
            AuthErrorBox(errorMessage: errorMessage),
          ],
          AppSpacing.v24,
          AppButton.primary(
            title: l10n.loginButton,
            borderRadius: AppRadius.br32,
            isLoading: isLoading,
            onTap: isLoading ? null : onLoginTap,
          ),
          AppSpacing.v32,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AuthSocialDivider(
              label: l10n.orLoginWith,
            ),
          ),
          AppSpacing.v32,
          AuthSocialButton(
            onGoogleTap: () async {
              final authProvider = context.read<AuthProvider>();
              final success = await authProvider.signInWithGoogle();
              if (success && context.mounted) {
                context.goNamed(AppRouter.homeName);
              }
            },
            onAppleTap: () {},
          ),
        ],
      ),
    );
  }
}
