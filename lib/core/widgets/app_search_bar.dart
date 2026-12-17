import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';

class AppSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool showClearButton;
  final VoidCallback? onClear;
  final int activeFilterCount;

  const AppSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Cari riwayat rekomendasi...',
    this.onFilterTap,
    this.onChanged,
    this.onSubmitted,
    this.showClearButton = false,
    this.onClear,
    this.activeFilterCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = activeFilterCount > 0;
    final filterBg = hasActiveFilter
        ? context.colors.onSurface
        : context.colors.primaryContainer;
    final filterFg = hasActiveFilter
        ? context.colors.surface
        : context.colors.onPrimaryContainer;

    return AppContainer(
      opacity: 0.85,
      showBorder: false,
      showShadow: false,
      width: double.infinity,
      borderRadius: AppRadius.br32,
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            size: 20,
            color: context.colors.outline,
          ),
          AppSpacing.h12,
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              cursorColor: context.colors.primary,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurface,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: context.text.bodyLarge?.copyWith(
                  color: context.colors.outline.withValues(alpha: 0.6),
                ),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          if (showClearButton) ...[
            AppSpacing.h8,
            InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: context.colors.outline,
                ),
              ),
            ),
          ],
          AppSpacing.h8,
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: filterBg,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onFilterTap,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSlidersHorizontal,
                        size: 18,
                        color: filterFg,
                      ),
                    ),
                  ),
                ),
              ),
              if (hasActiveFilter)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.surfaceContainerLowest,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      activeFilterCount.toString(),
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
