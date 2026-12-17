import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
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
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  double _scrollOffset = 0.0;
  ProductFilter _filter = const ProductFilter();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final clamped = offset.clamp(0.0, 40.0);
    if (clamped != _scrollOffset) {
      setState(() => _scrollOffset = clamped);
    }
  }

  void _resetAllFilters() {
    _searchController.clear();
    setState(() {
      _filter = _filter.resetAll();
    });
    _scrollToTop();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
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
    final filteredProducts = _filter.apply(allProducts);
    final isInitialLoading = recommendation.isLoading && allProducts.isEmpty;

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: 'Daftar Produk',
        scrollOffset: _scrollOffset,
        leadingWidth: 66,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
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
        actions: const [],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSpacing.v12,
            // Pencarian & tombol filter bottom sheet
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppSearchBar(
                controller: _searchController,
                hintText: 'Cari merek atau nama sunscreen...',
                showClearButton: _filter.searchQuery.isNotEmpty,
                activeFilterCount: _filter.activeSheetFilterCount,
                onChanged: (value) {
                  setState(() {
                    _filter = _filter.copyWith(searchQuery: value);
                  });
                },
                onClear: () {
                  _searchController.clear();
                  setState(() {
                    _filter = _filter.copyWith(searchQuery: '');
                  });
                },
                onFilterTap: () => _openFilterSheet(allProducts),
              ),
            ),
            AppSpacing.v12,

            // Tab kategori jenis sunscreen
            ProductCategoryTabs(
              selectedCategory: _filter.category,
              counts: categoryCounts,
              onSelected: (category) {
                setState(() {
                  _filter = _filter.copyWith(category: category);
                });
                _scrollToTop();
              },
            ),
            AppSpacing.v12,

            // Baris ringkasan jumlah hasil & aksi reset cepat
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _filter.hasAnyFilter
                        ? 'Menampilkan ${filteredProducts.length} dari ${allProducts.length} produk'
                        : '${allProducts.length} produk sunscreen tersedia',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.outline,
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (_filter.hasAnyFilter)
                    GestureDetector(
                      onTap: _resetAllFilters,
                      child: Text(
                        'Reset Filter',
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            AppSpacing.v12,

            // Grid produk penuh yang scrollable secara native
            Expanded(
              child: _buildBody(
                context,
                isInitialLoading: isInitialLoading,
                filteredProducts: filteredProducts,
                allProductsEmpty: allProducts.isEmpty,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required bool isInitialLoading,
    required List<Map<String, dynamic>> filteredProducts,
    required bool allProductsEmpty,
  }) {
    if (isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (allProductsEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: AppEmptyState(
            icon: HugeIcons.strokeRoundedSun02,
            title: 'Produk Belum Tersedia',
            description:
                'Daftar produk sunscreen belum dapat dimuat saat ini.',
          ),
        ),
      );
    }

    if (filteredProducts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppEmptyState(
                icon: HugeIcons.strokeRoundedSearch01,
                title: 'Produk Tidak Ditemukan',
                description:
                    'Tidak ada sunscreen yang cocok dengan pencarian atau filter yang dipilih.',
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
                      'Reset Semua Filter',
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
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: filteredProducts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        return HomeRecommendationCard(product: filteredProducts[index]);
      },
    );
  }
}
