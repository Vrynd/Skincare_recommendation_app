import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_form_provider.dart';

/// Bottom sheet menu untuk memilih mode rekomendasi (Cari Produk / Hari Ini)
/// dan mengatur ulang formulir agar mode Hari Ini tidak langsung tampil di layar utama.
class RecommendationMenuSheet extends StatelessWidget {
  const RecommendationMenuSheet({super.key});

  static void show(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      showHandle: true,
      wrapInScrollView: true,
      padding: EdgeInsets.zero,
      child: const RecommendationMenuSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recStrings = context.l10n.recommendation;
    final formProvider = context.watch<RecommendationFormProvider>();
    final bottomPad = MediaQuery.of(context).padding.bottom + 20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBottomSheetHeader(
          title: recStrings.menuTitle,
          subtitle: recStrings.menuSubtitle,
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                recStrings.menuModeSection,
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: context.colors.outline,
                ),
              ),
              AppSpacing.v8,
              AppContainer.bordered(
                borderRadius: AppRadius.br24,
                borderColor: context.colors.outline.withValues(alpha: 0.12),
                padding: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeTile(
                      context,
                      icon: HugeIcons.strokeRoundedDroplet,
                      iconColor: AppColors.accentPurple,
                      title: recStrings.tabRoutine,
                      subtitle: recStrings.menuRoutineDesc,
                      isSelected: formProvider.isRoutineMode,
                      showDivider: true,
                      onTap: () {
                        formProvider.setSelectedModeIndex(0);
                        Navigator.of(context).pop();
                      },
                    ),
                    _buildModeTile(
                      context,
                      icon: HugeIcons.strokeRoundedSun02,
                      iconColor: AppColors.accentOrange,
                      title: recStrings.tabToday,
                      subtitle: recStrings.menuTodayDesc,
                      isSelected: formProvider.isTodayMode,
                      showDivider: false,
                      onTap: () {
                        formProvider.setSelectedModeIndex(1);
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
              AppSpacing.v16,
              AppContainer.bordered(
                borderRadius: AppRadius.br24,
                borderColor: context.colors.outline.withValues(alpha: 0.12),
                padding: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: AppTile.modern(
                  icon: Icons.refresh_rounded,
                  iconColor: context.colors.outline,
                  title: recStrings.menuResetForm,
                  subtitle: recStrings.menuResetFormDesc,
                  onTap: () {
                    formProvider.resetForm();
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModeTile(
    BuildContext context, {
    required dynamic icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isSelected,
    required bool showDivider,
    required VoidCallback onTap,
  }) {
    return AppTile.modern(
      icon: icon,
      iconColor: isSelected ? context.colors.primary : iconColor,
      title: title,
      subtitle: subtitle,
      showDivider: showDivider,
      trailing: isSelected
          ? Icon(
              Icons.check_circle_rounded,
              color: context.colors.primary,
              size: 20,
            )
          : Icon(
              Icons.radio_button_unchecked_rounded,
              color: context.colors.outline.withValues(alpha: 0.4),
              size: 20,
            ),
      onTap: onTap,
    );
  }
}
