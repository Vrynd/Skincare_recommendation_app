import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';

class LanguangeSheet extends StatelessWidget {
  final String currentValue;
  final Function(String) onSelected;

  const LanguangeSheet({
    super.key,
    required this.currentValue,
    required this.onSelected,
  });

  static Future<void> show({
    required BuildContext context,
    required String currentValue,
    required Function(String) onSelected,
  }) {
    return AppBottomSheet.show(
      context: context,
      padding: EdgeInsets.zero,
      child: LanguangeSheet(
        currentValue: currentValue,
        onSelected: onSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n.account;
    final List<Map<String, dynamic>> options = [
      {
        'title': l10n.langIdTitle,
        'subtitle': l10n.langIdSubtitle,
        'value': 'Indonesia',
        'icon': HugeIcons.strokeRoundedTranslation,
      },
      {
        'title': l10n.langEnTitle,
        'subtitle': l10n.langEnSubtitle,
        'value': 'English',
        'icon': HugeIcons.strokeRoundedGlobal,
      },
    ];

    final bottomPad = MediaQuery.of(context).padding.bottom + 20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBottomSheetHeader(
          title: l10n.languageSheetTitle,
          subtitle: l10n.languageSheetDesc,
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, bottomPad),
          child: AppContainer.bordered(
            borderRadius: AppRadius.br24,
            padding: EdgeInsets.zero,
            borderColor: context.colors.outline.withValues(alpha: 0.12),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: options.map((option) {
                final bool isActive = currentValue == option['value'];
                final bool isLast = options.last == option;

                return Column(
                  children: [
                    AppTile.modern(
                      icon: option['icon'],
                      title: option['title'],
                      subtitle: option['subtitle'],
                      onTap: () {
                        onSelected(option['value']);
                        Navigator.pop(context);
                      },
                      trailing: isActive
                          ? HugeIcon(
                              icon: HugeIcons.strokeRoundedCheckmarkBadge01,
                              color: context.colors.primary,
                              size: 20,
                            )
                          : null,
                    ),
                    if (!isLast)
                      const AppDivider.dashed(indent: 0, endIndent: 0),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
