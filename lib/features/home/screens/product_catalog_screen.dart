import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_search_bar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/home/models/product_filter.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/home/widgets/home_recommendation_card.dart';
import 'package:recommendation_app/features/home/widgets/product_category_tabs.dart';
import 'package:recommendation_app/features/home/widgets/product_filter_sheet.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({super.key});

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  static const double _transitionDistance = 56.0;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _bodySearchFocusNode = FocusNode();
  final FocusNode _appBarSearchFocusNode = FocusNode();
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier(0.0);
  final ValueNotifier<int> _focusEpochNotifier = ValueNotifier(0);

  ProductFilter _filter = const ProductFilter();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _bodySearchFocusNode.addListener(_onFocusChanged);
    _appBarSearchFocusNode.addListener(_onFocusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<RecommendationProvider>();
      if (provider.dbSunscreens.isEmpty && !provider.isLoading) {
        provider.fetchActiveSunscreens();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _bodySearchFocusNode.removeListener(_onFocusChanged);
    _bodySearchFocusNode.dispose();
    _appBarSearchFocusNode.removeListener(_onFocusChanged);
    _appBarSearchFocusNode.dispose();
    _scrollOffsetNotifier.dispose();
    _focusEpochNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset.clamp(0.0, _transitionDistance + 24);
    if (offset != _scrollOffsetNotifier.value) {
      _scrollOffsetNotifier.value = offset;
    }
  }

  void _onFocusChanged() {
    _focusEpochNotifier.value++;
  }

  double _resolveProgress(double offset) {
    if (_appBarSearchFocusNode.hasFocus) return 1.0;
    if (_bodySearchFocusNode.hasFocus) return 0.0;
    return (offset / _transitionDistance).clamp(0.0, 1.0);
  }

  void _onSearchChanged(String value) {
    setState(() {
      _filter = _filter.copyWith(searchQuery: value);
    });
  }

  void _onSearchCleared() {
    _searchController.clear();
    setState(() {
      _filter = _filter.copyWith(searchQuery: '');
    });
  }

  void _resetAllFilters() {
    _searchController.clear();
    _appBarSearchFocusNode.unfocus();
    _bodySearchFocusNode.unfocus();
    setState(() {
      _filter = _filter.resetAll();
    });
    _scrollToTop();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openFilterSheet(List<Map<String, dynamic>> allProducts) async {
    await ProductFilterSheet.show(
      context: context,
      initialFilter: _filter,
      allProducts: allProducts,
      onApply: (nextFilter) {
        setState(() => _filter = nextFilter);
        _scrollToTop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = context.watch<HomeLocationProvider>();
    final recommendation = context.watch<RecommendationProvider>();

    final allProducts = recommendation.getSunscreensForUv(location.uvIndex);
    final categoryCounts = _filter.countByCategory(allProducts);
    final homeStrings = context.l10n.home;
    final filteredProducts = _filter.apply(allProducts);
    final isInitialLoading = recommendation.isLoading && allProducts.isEmpty;

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: homeStrings.productListTitle,
        toolbarHeight: 68.0,
        scrollOffset: 0.0,
        leadingWidth: 68,
        titleSpacing: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Center(
            child: NavigationCircleButton(
              size: 48,
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRouter.homePath);
                }
              },
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft02,
                color: context.colors.onSurface,
                size: 24,
              ),
            ),
          ),
        ),
        titleWidget: ValueListenableBuilder<double>(
          valueListenable: _scrollOffsetNotifier,
          builder: (context, offset, _) {
            return ValueListenableBuilder<int>(
              valueListenable: _focusEpochNotifier,
              builder: (context, _, __) {
                final t = _resolveProgress(offset);
                final titleOpacity = (1.0 - t * 2.1).clamp(0.0, 1.0);
                final searchT = ((t - 0.32) / 0.68).clamp(0.0, 1.0);
                final easedSearchT = Curves.easeOutCubic.transform(searchT);
                final isSearchInteractive = t >= 0.6;

                return Padding(
                  padding: const EdgeInsets.only(left: 12, right: 20),
                  child: SizedBox(
                    height: 48,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        IgnorePointer(
                          ignoring: isSearchInteractive,
                          child: Opacity(
                            opacity: titleOpacity,
                            child: Transform.translate(
                              offset: Offset(0, -8 * t),
                              child: Text(
                                homeStrings.productListTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.headlineMedium?.copyWith(
                                  color: context.colors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IgnorePointer(
                          ignoring: !isSearchInteractive,
                          child: Opacity(
                            opacity: easedSearchT,
                            child: Transform.translate(
                              offset: Offset(0, 8 * (1.0 - easedSearchT)),
                              child: Transform.scale(
                                scale: 0.97 + (0.03 * easedSearchT),
                                alignment: Alignment.centerLeft,
                                child: AppSearchBar(
                                  compact: true,
                                  controller: _searchController,
                                  focusNode: _appBarSearchFocusNode,
                                  hintText:
                                      homeStrings.catalogSearchCompactHint,
                                  showClearButton:
                                      _filter.searchQuery.isNotEmpty,
                                  activeFilterCount:
                                      _filter.activeSheetFilterCount,
                                  onChanged: _onSearchChanged,
                                  onClear: _onSearchCleared,
                                  onFilterTap: () =>
                                      _openFilterSheet(allProducts),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        actions: const [],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: CustomScrollView(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Search bar utama dengan fade-out halus seiring scroll
            SliverToBoxAdapter(
              child: ValueListenableBuilder<double>(
                valueListenable: _scrollOffsetNotifier,
                builder: (context, offset, child) {
                  return ValueListenableBuilder<int>(
                    valueListenable: _focusEpochNotifier,
                    builder: (context, _, __) {
                      final t = _resolveProgress(offset);
                      final bodyOpacity = (1.0 - t * 1.4).clamp(0.0, 1.0);
                      return IgnorePointer(
                        ignoring: t >= 0.55,
                        child: Opacity(
                          opacity: bodyOpacity,
                          child: Transform.scale(
                            scale: 1.0 - (0.03 * t),
                            alignment: Alignment.topCenter,
                            child: child,
                          ),
                        ),
                      );
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                  child: AppSearchBar(
                    controller: _searchController,
                    focusNode: _bodySearchFocusNode,
                    hintText: homeStrings.catalogSearchHint,
                    showClearButton: _filter.searchQuery.isNotEmpty,
                    activeFilterCount: _filter.activeSheetFilterCount,
                    onChanged: _onSearchChanged,
                    onClear: _onSearchCleared,
                    onFilterTap: () => _openFilterSheet(allProducts),
                  ),
                ),
              ),
            ),

            // Tab kategori tetap menempel (pinned) di bawah AppBar
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyCategoryHeaderDelegate(
                selectedCategory: _filter.category,
                counts: categoryCounts,
                backgroundColor: context.colors.lightBackground,
                borderColor: context.colors.outline.withValues(alpha: 0.08),
                onSelected: (category) {
                  setState(() {
                    _filter = _filter.copyWith(category: category);
                  });
                  _scrollToTop();
                },
              ),
            ),

            // Ringkasan hasil filter & reset cepat (hanya muncul saat filter/pencarian aktif)
            SliverToBoxAdapter(
              child: _filter.hasAnyFilter
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            homeStrings.showingProductsCount(
                              filteredProducts.length,
                            ),
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.outline,
                              fontWeight: FontWeight.w500,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: _resetAllFilters,
                            child: Text(
                              homeStrings.resetFilter,
                              style: context.text.labelMedium?.copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(height: 12),
            ),

            // Konten utama: loading / empty / grid produk
            ..._buildContentSlivers(
              context,
              isInitialLoading: isInitialLoading,
              filteredProducts: filteredProducts,
              allProductsEmpty: allProducts.isEmpty,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContentSlivers(
    BuildContext context, {
    required bool isInitialLoading,
    required List<Map<String, dynamic>> filteredProducts,
    required bool allProductsEmpty,
  }) {
    if (isInitialLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (allProductsEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: AppEmptyState(
                icon: HugeIcons.strokeRoundedSun02,
                title: context.l10n.home.catalogEmptyTitle,
                description: context.l10n.home.catalogEmptyDesc,
              ),
            ),
          ),
        ),
      ];
    }

    if (filteredProducts.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppEmptyState(
                    icon: HugeIcons.strokeRoundedSearch01,
                    title: context.l10n.home.catalogNotFoundTitle,
                    description: context.l10n.home.catalogNotFoundDesc,
                    height: 200,
                  ),
                  AppSpacing.v16,
                  Material(
                    color: context.colors.onSurface,
                    borderRadius: AppRadius.br24,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _resetAllFilters,
                      borderRadius: AppRadius.br24,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Text(
                          context.l10n.home.resetAllFilters,
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.surface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(context).padding.bottom + 28,
        ),
        sliver: SliverGrid.builder(
          itemCount: filteredProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final product = filteredProducts[index];
            final productId = (product['product_id'] ?? '').toString();
            return HomeRecommendationCard(
              product: product,
              onTap: productId.isEmpty
                  ? null
                  : () => context.push(
                        '${AppRouter.productDetailPath}/$productId',
                        extra: product,
                      ),
            );
          },
        ),
      ),
    ];
  }
}

class _StickyCategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  final ProductCategoryTab selectedCategory;
  final Map<ProductCategoryTab, int> counts;
  final Color backgroundColor;
  final Color borderColor;
  final ValueChanged<ProductCategoryTab> onSelected;

  const _StickyCategoryHeaderDelegate({
    required this.selectedCategory,
    required this.counts,
    required this.backgroundColor,
    required this.borderColor,
    required this.onSelected,
  });

  @override
  double get minExtent => 54.0;

  @override
  double get maxExtent => 54.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: overlapsContent ? borderColor : Colors.transparent,
            width: 1,
          ),
        ),
      ),
      alignment: Alignment.center,
      child: ProductCategoryTabs(
        selectedCategory: selectedCategory,
        counts: counts,
        onSelected: onSelected,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyCategoryHeaderDelegate oldDelegate) {
    return oldDelegate.selectedCategory != selectedCategory ||
        !mapEquals(oldDelegate.counts, counts) ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor;
  }
}
