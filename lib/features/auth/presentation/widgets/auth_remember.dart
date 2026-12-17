import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_checkbox.dart';

class AuthRemember extends StatelessWidget {
  final bool rememberMeValue;
  final ValueChanged<bool> onRememberMeChanged;
  final VoidCallback onForgotPasswordTap;

  const AuthRemember({
    super.key,
    required this.rememberMeValue,
    required this.onRememberMeChanged,
    required this.onForgotPasswordTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n.auth;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AppCheckbox(
          value: rememberMeValue,
          label: l10n.rememberMe,
          onChanged: onRememberMeChanged,
        ),
        // Lupa Kata Sandi
        GestureDetector(
          onTap: onForgotPasswordTap,
          child: Text(
            l10n.forgotPassword,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
