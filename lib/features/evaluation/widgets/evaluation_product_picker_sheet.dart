import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/utils/product_asset_util.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';

/// Bottom sheet untuk mencari dan memilih sunscreen yang sudah dimiliki
/// atau sedang digunakan pengguna untuk dievaluasi kecocokannya.
class EvaluationProductPickerSheet extends StatefulWidget {
  final List<EvaluationProduct> products;
  final EvaluationProduct? selectedProduct;
  final ValueChanged<EvaluationProduct> onProductSelected;

  const EvaluationProductPickerSheet({
    super.key,
    required this.products,
    this.selectedProduct,
    required this.onProductSelected,
  });

  static void show({
    required BuildContext context,
    required List<EvaluationProduct> products,
    EvaluationProduct? selectedProduct,
    required ValueChanged<EvaluationProduct> onProductSelected,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    AppBottomSheet.show(
      context: context,
      showHandle: true,
      wrapInScrollView: false,
      height: screenHeight * 0.85,
      padding: EdgeInsets.zero,
      child: EvaluationProductPickerSheet(
        products: products,
        selectedProduct: selectedProduct,
        onProductSelected: onProductSelected,
      ),
    );
  }

  @override
  State<EvaluationProductPickerSheet> createState() =>
      _EvaluationProductPickerSheetState();
}

class _EvaluationProductPickerSheetState
    extends State<EvaluationProductPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EvaluationProduct> get _filteredProducts {
    if (_searchQuery.isEmpty) return widget.products;
    return widget.products.where((item) {
      return item.productName.toLowerCase().contains(_searchQuery) ||
          item.brandName.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final evalStrings = context.l10n.evaluation;
    final items = _filteredProducts;
    final isSearching = _searchQuery.isNotEmpty;
    final bottomPad = MediaQuery.of(context).padding.bottom + 20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppBottomSheetHeader(
          title: evalStrings.pickerTitle,
          subtitle: evalStrings.pickerDesc,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHighest
                        .withValues(alpha: 0.4),
                    borderRadius: AppRadius.br16,
                    border: Border.all(
                      color: context.colors.outline.withValues(alpha: 0.15),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: context.text.bodyMedium,
                    decoration: InputDecoration(
                      hintText: evalStrings.pickerSearchHint,
                      hintStyle: context.text.bodyMedium?.copyWith(
                        color: context.colors.outline,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.colors.outline,
                        size: 22,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                AppSpacing.v16,
                Text(
                  isSearching
                      ? evalStrings.pickerSearchCount(items.length)
                      : evalStrings.pickerCatalogCount(items.length),
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.outline,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.9,
                  ),
                ),
                AppSpacing.v12,
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              evalStrings.pickerEmpty,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.outline,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.only(top: 4, bottom: bottomPad),
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (context, index) {
                            final product = items[index];
                            final isSelected =
                                widget.selectedProduct?.productId ==
                                    product.productId;
                            return _PickerGridCard(
                              product: product,
                              isSelected: isSelected,
                              onTap: () {
                                widget.onProductSelected(product);
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PickerGridCard extends StatelessWidget {
  final EvaluationProduct product;
  final bool isSelected;
  final VoidCallback onTap;

  const _PickerGridCard({
    required this.product,
    required this.isSelected,
    required this.onTap,
  });

  Color _brandColor(String brand) {
    const accents = [
      AppColors.accentPurple,
      AppColors.accentOrange,
      AppColors.accentPink,
      AppColors.accentIndigo,
      AppColors.accentBlue,
      AppColors.accentTeal,
      AppColors.accentAmber,
      AppColors.accentRed,
      AppColors.accentLavender,
      AppColors.accentSage,
      AppColors.accentCyan,
    ];
    var hash = 5381;
    for (final c in brand.toLowerCase().codeUnits) {
      hash = ((hash << 5) + hash + c) & 0x7FFFFFFF;
    }
    return accents[hash % accents.length];
  }

  Widget _buildPlaceholder(Color brandColor) {
    final label = product.texture.isNotEmpty
        ? product.texture.toUpperCase()
        : 'SUNSCREEN';
    return Container(
      color: brandColor.withValues(alpha: 0.08),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 14,
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.25),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(5),
                  ),
                ),
              ),
              Container(
                width: 44,
                height: 64,
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: brandColor.withValues(alpha: 0.3),
                  ),
                ),
                alignment: Alignment.center,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: brandColor.withValues(alpha: 0.7),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brandColor = _brandColor(product.brandName);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeBg = isDark ? const Color(0xFF3F2D0B) : const Color(0xFFFEF3C7);
    final badgeText =
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.br24,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest.withValues(alpha: 0.9),
          borderRadius: AppRadius.br24,
          border: Border.all(
            color: isSelected
                ? context.colors.primary
                : context.colors.outline.withValues(alpha: 0.12),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        padding: const EdgeInsets.all(5),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            children: [
              Positioned.fill(
                child: ProductAssetHelper.buildImage(
                  productCode: product.productCode,
                  productName: product.productName,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholder(brandColor),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 24, 10, 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        context.colors.surfaceContainerLowest
                            .withValues(alpha: 0.0),
                        context.colors.surfaceContainerLowest
                            .withValues(alpha: 0.72),
                        context.colors.surfaceContainerLowest
                            .withValues(alpha: 0.97),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.brandName.toUpperCase(),
                        style: context.text.labelSmall?.copyWith(
                          color: brandColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 9.5,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.cleanName,
                        style: context.text.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.onSurface,
                          height: 1.22,
                          fontSize: 11.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          _SpecChip(
                            label: product.spfLabel,
                            bg: badgeBg,
                            fg: badgeText,
                          ),
                          _SpecChip(
                            label: product.paGrade,
                            bg: badgeBg,
                            fg: badgeText,
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colors.primary,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: context.colors.onPrimary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _SpecChip({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.bold,
          fontSize: 8.5,
        ),
      ),
    );
  }
}
