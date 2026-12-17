import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/home/models/product_filter.dart';

class ProductFilterSheet extends StatefulWidget {
  final ProductFilter initialFilter;
  final List<Map<String, dynamic>> allProducts;
  final ValueChanged<ProductFilter> onApply;

  const ProductFilterSheet({
    super.key,
    required this.initialFilter,
    required this.allProducts,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    required ProductFilter initialFilter,
    required List<Map<String, dynamic>> allProducts,
    required ValueChanged<ProductFilter> onApply,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    return AppBottomSheet.show(
      context: context,
      showHandle: true,
      wrapInScrollView: false,
      height: screenHeight * 0.78,
      padding: EdgeInsets.zero,
      child: ProductFilterSheet(
        initialFilter: initialFilter,
        allProducts: allProducts,
        onApply: onApply,
      ),
    );
  }

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  late ProductFilter _draft;
  late final List<String> _availableTextures;
  late final List<String> _availableFinishes;

  static const _spfOptions = <({String label, int? value})>[
    (label: 'Semua', value: null),
    (label: 'SPF 30+', value: 30),
    (label: 'SPF 45+', value: 45),
    (label: 'SPF 50+', value: 50),
  ];

  static const _paOptions = <({String label, String? value})>[
    (label: 'Semua', value: null),
    (label: 'PA++', value: 'PA++'),
    (label: 'PA+++', value: 'PA+++'),
    (label: 'PA++++', value: 'PA++++'),
  ];

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
    _availableTextures = _extractDistinctValues('texture');
    _availableFinishes = _extractDistinctValues('finish');
  }

  List<String> _extractDistinctValues(String key) {
    final values = <String>{};
    for (final product in widget.allProducts) {
      final raw = (product[key] as String? ?? '').trim().toLowerCase();
      if (raw.isNotEmpty) {
        values.add(raw);
      }
    }
    final list = values.toList()..sort();
    return list;
  }

  void _toggleTexture(String value) {
    final next = Set<String>.from(_draft.textures);
    if (next.contains(value)) {
      next.remove(value);
    } else {
      next.add(value);
    }
    setState(() => _draft = _draft.copyWith(textures: next));
  }

  void _toggleFinish(String value) {
    final next = Set<String>.from(_draft.finishes);
    if (next.contains(value)) {
      next.remove(value);
    } else {
      next.add(value);
    }
    setState(() => _draft = _draft.copyWith(finishes: next));
  }

  @override
  Widget build(BuildContext context) {
    final homeStrings = context.l10n.home;
    final commonStrings = context.l10n.common;
    final matchingCount = _draft.apply(widget.allProducts).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header tetap
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                homeStrings.filterSheetTitle,
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurface,
                ),
              ),
              if (_draft.hasSheetFilters)
                TextButton(
                  onPressed: () {
                    setState(() => _draft = _draft.clearSheetFilters());
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    commonStrings.reset,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: context.colors.outline.withValues(alpha: 0.1),
        ),

        // Konten filter scrollable
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FilterSection(
                  title: homeStrings.filterSortBy,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ProductSortOption.values.map((option) {
                      return _FilterChipButton(
                        label: homeStrings.productSortLabel(option),
                        isSelected: _draft.sortBy == option,
                        onTap: () {
                          setState(() {
                            _draft = _draft.copyWith(sortBy: option);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.v20,
                _FilterSection(
                  title: homeStrings.filterMinSpf,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _spfOptions.map((option) {
                      return _FilterChipButton(
                        label: option.value == null
                            ? commonStrings.allCategory
                            : option.label,
                        isSelected: _draft.minSpf == option.value,
                        onTap: () {
                          setState(() {
                            _draft = option.value == null
                                ? _draft.copyWith(clearMinSpf: true)
                                : _draft.copyWith(minSpf: option.value);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.v20,
                _FilterSection(
                  title: homeStrings.filterPaGrade,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _paOptions.map((option) {
                      return _FilterChipButton(
                        label: option.value == null
                            ? commonStrings.allCategory
                            : option.label,
                        isSelected: _draft.paGrade == option.value,
                        onTap: () {
                          setState(() {
                            _draft = option.value == null
                                ? _draft.copyWith(clearPaGrade: true)
                                : _draft.copyWith(paGrade: option.value);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                if (_availableTextures.isNotEmpty) ...[
                  AppSpacing.v20,
                  _FilterSection(
                    title: homeStrings.filterTexture,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableTextures.map((texture) {
                        return _FilterChipButton(
                          label: ProductFilter.formatTextureLabel(texture),
                          isSelected: _draft.textures.contains(texture),
                          onTap: () => _toggleTexture(texture),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                if (_availableFinishes.isNotEmpty) ...[
                  AppSpacing.v20,
                  _FilterSection(
                    title: homeStrings.filterFinish,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableFinishes.map((finish) {
                        return _FilterChipButton(
                          label: ProductFilter.formatFinishLabel(finish),
                          isSelected: _draft.finishes.contains(finish),
                          onTap: () => _toggleFinish(finish),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Footer aksi tetap
        Container(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            border: Border(
              top: BorderSide(
                color: context.colors.outline.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: Material(
            color: context.colors.onSurface,
            borderRadius: AppRadius.br16,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                widget.onApply(_draft);
                Navigator.of(context).pop();
              },
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: Center(
                  child: Text(
                    homeStrings.showMatchingProducts(matchingCount),
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.surface,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.text.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? context.colors.onSurface
        : context.colors.surfaceContainerLow.withValues(alpha: 0.6);
    final textColor =
        isSelected ? context.colors.surface : context.colors.onSurface;
    final borderColor = isSelected
        ? context.colors.onSurface
        : context.colors.outline.withValues(alpha: 0.16);

    return Material(
      color: bgColor,
      borderRadius: AppRadius.br24,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.br24,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.br24,
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: textColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
