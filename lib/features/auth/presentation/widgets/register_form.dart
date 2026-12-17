import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_text_field.dart';
import 'package:recommendation_app/features/auth/presentation/utils/auth_validator.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_social_button.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_social_divider.dart';
import 'package:recommendation_app/features/auth/presentation/widgets/auth_error_box.dart';
import 'package:go_router/go_router.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';

class RegisterForm extends StatelessWidget with AuthValidator {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onRegisterTap;
  final bool isLoading;

  const RegisterForm({
    super.key,
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.passwordController,
    required this.onRegisterTap,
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
            controller: fullNameController,
            label: l10n.fullNameLabel,
            hintText: l10n.fullNameHint,
            prefixIcon: HugeIcons.strokeRoundedUser,
            validator: (value) => validateFullName(value, strings: l10n),
          ),
          AppSpacing.v20,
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
          if (errorMessage != null) ...[
            AppSpacing.v20,
            AuthErrorBox(errorMessage: errorMessage),
          ],
          AppSpacing.v32,
          AppButton.primary(
            title: l10n.registerButton,
            borderRadius: AppRadius.br32,
            isLoading: isLoading,
            onTap: isLoading ? null : onRegisterTap,
          ),
          AppSpacing.v32,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AuthSocialDivider(
              label: l10n.orRegisterWith,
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
