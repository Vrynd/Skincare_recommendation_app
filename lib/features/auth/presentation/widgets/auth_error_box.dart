import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';

class AuthErrorBox extends StatelessWidget {
  final String errorMessage;

  const AuthErrorBox({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.error;
    final friendlyMessage = context.l10n.auth.translateError(errorMessage);

    return AppContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: AppRadius.br12,
      color: color,
      opacity: 0.08,
      showBorder: true,
      borderColor: color.withValues(alpha: 0.25),
      showShadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedAlertCircle,
              color: color,
              size: 20,
            ),
          ),
          Expanded(
            child: Text(
              friendlyMessage,
              style: context.text.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
