import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/features/home/models/product_filter.dart';

class ProductCategoryTabs extends StatelessWidget {
  final ProductCategoryTab selectedCategory;
  final Map<ProductCategoryTab, int> counts;
  final ValueChanged<ProductCategoryTab> onSelected;

  const ProductCategoryTabs({
    super.key,
    required this.selectedCategory,
    required this.counts,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: ProductCategoryTab.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = ProductCategoryTab.values[index];
          final isSelected = tab == selectedCategory;
          final count = counts[tab] ?? 0;

          final bgColor = isSelected
              ? context.colors.onSurface
              : context.colors.surfaceContainerLowest;
          final textColor = isSelected
              ? context.colors.surface
              : context.colors.onSurface;
          final countColor = isSelected
              ? context.colors.surface.withValues(alpha: 0.72)
              : context.colors.outline;
          final borderColor = isSelected
              ? context.colors.onSurface
              : context.colors.outline.withValues(alpha: 0.14);

          return Material(
            color: bgColor,
            borderRadius: AppRadius.br24,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelected(tab),
              borderRadius: AppRadius.br24,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.br24,
                  border: Border.all(color: borderColor, width: 1.0),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.home.sunscreenTypeFilterLabel(tab),
                      style: context.text.bodyMedium?.copyWith(
                        color: textColor,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      count.toString(),
                      style: context.text.labelMedium?.copyWith(
                        color: countColor,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
