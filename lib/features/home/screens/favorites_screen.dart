import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/account/widgets/confirm_sheet.dart';
import 'package:recommendation_app/features/home/provider/bookmark_provider.dart';
import 'package:recommendation_app/features/home/widgets/favorite_product_list_tile.dart';
import 'package:recommendation_app/features/home/widgets/home_recommendation_card.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final clamped = _scrollController.offset.clamp(0.0, 40.0);
    if (clamped != _scrollOffset) {
      setState(() => _scrollOffset = clamped);
    }
  }

  void _toggleLayout(BookmarkProvider bookmarkProvider) {
    if (_scrollOffset != 0.0) {
      setState(() => _scrollOffset = 0.0);
    }
    bookmarkProvider.toggleViewMode();
  }

  void _confirmClearAll(BuildContext context) {
    final homeStrings = context.l10nRead.home;
    ConfirmSheet.show(
      context: context,
      title: homeStrings.favoritesClearTitle,
      description: homeStrings.favoritesClearDesc,
      confirmText: homeStrings.favoritesClearConfirm,
      isDanger: true,
      icon: HugeIcons.strokeRoundedDelete02,
      onConfirm: () => context.read<BookmarkProvider>().clearAll(),
    );
  }

  void _openProductDetail(Map<String, dynamic> product) {
    final productId = (product['product_id'] ?? '').toString();
    if (productId.isEmpty) return;
    context.push(
      '${AppRouter.productDetailPath}/$productId',
      extra: product,
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeStrings = context.l10n.home;
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final recommendationProvider = context.watch<RecommendationProvider>();
    final favorites = bookmarkProvider.resolveBookmarkedProducts(
      recommendationProvider.dbSunscreens,
    );
    final isGrid = bookmarkProvider.isGridView;
    final isLoadingProducts =
        recommendationProvider.isLoading &&
        recommendationProvider.dbSunscreens.isEmpty &&
        bookmarkProvider.count > 0;

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: homeStrings.favoritesTitle,
        scrollOffset: _scrollOffset,
        leadingWidth: 68,
        titleSpacing: 12,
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
        actions: favorites.isNotEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Center(
                    child: AppContainer(
                      opacity: 0.8,
                      width: null,
                      height: 50,
                      showShadow: false,
                      borderRadius: AppRadius.br32,
                      padding: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _toggleLayout(bookmarkProvider),
                              borderRadius: BorderRadius.circular(46),
                              child: AppContainer(
                                color: context.colors.onSurfaceVariant,
                                opacity: 0.06,
                                showBorder: false,
                                showShadow: false,
                                width: 46,
                                height: 46,
                                padding: EdgeInsets.zero,
                                shape: BoxShape.circle,
                                child: Center(
                                  child: Icon(
                                    isGrid
                                        ? Icons.view_agenda_outlined
                                        : Icons.grid_view_rounded,
                                    color: context.colors.onSurface,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _confirmClearAll(context),
                              borderRadius: BorderRadius.circular(100),
                              child: SizedBox(
                                width: 46,
                                height: 46,
                                child: Center(
                                  child: HugeIcon(
                                    icon: HugeIcons.strokeRoundedDelete02,
                                    color: context.colors.error,
                                    size: 20,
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
              ]
            : const [],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: _buildBody(
          context,
          isLoading: isLoadingProducts,
          favorites: favorites,
          isGrid: isGrid,
          bookmarkProvider: bookmarkProvider,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required bool isLoading,
    required List<Map<String, dynamic>> favorites,
    required bool isGrid,
    required BookmarkProvider bookmarkProvider,
  }) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (favorites.isEmpty) {
      final homeStrings = context.l10n.home;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppEmptyState(
                icon: HugeIcons.strokeRoundedBookmark02,
                title: homeStrings.favoritesEmptyTitle,
                description: homeStrings.favoritesEmptyDesc,
                height: 210,
              ),
              AppSpacing.v16,
              Material(
                color: context.colors.onSurface,
                borderRadius: AppRadius.br24,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push(AppRouter.productsPath),
                  borderRadius: AppRadius.br24,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    child: Text(
                      homeStrings.favoritesBrowseAction,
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

    final homeStrings = context.l10n.home;
    final commonStrings = context.l10n.common;
    final contentPadding = EdgeInsets.fromLTRB(
      20,
      12,
      20,
      MediaQuery.of(context).padding.bottom + 28,
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: isGrid
          ? GridView.builder(
              key: const ValueKey('favorites-grid'),
              controller: _scrollController,
              padding: contentPadding,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: favorites.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final product = favorites[index];
                return HomeRecommendationCard(
                  product: product,
                  onTap: () => _openProductDetail(product),
                );
              },
            )
          : ListView.separated(
              key: const ValueKey('favorites-list'),
              controller: _scrollController,
              padding: contentPadding,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: favorites.length,
              separatorBuilder: (_, __) => AppSpacing.v12,
              itemBuilder: (context, index) {
                final product = favorites[index];
                final productId = (product['product_id'] ?? '').toString();
                final tile = FavoriteProductListTile(
                  product: product,
                  onTap: () => _openProductDetail(product),
                  onRemoveBookmark: productId.isEmpty
                      ? null
                      : () => bookmarkProvider.toggleBookmark(productId),
                );

                if (productId.isEmpty) return tile;

                return Dismissible(
                  key: ValueKey('dismiss-favorite-$productId'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: context.colors.error.withValues(alpha: 0.12),
                      borderRadius: AppRadius.br24,
                      border: Border.all(
                        color: context.colors.error.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedDelete02,
                          color: context.colors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          commonStrings.delete,
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  onDismissed: (_) {
                    bookmarkProvider.toggleBookmark(productId);
                    AppSnackBar.showInfo(
                      context,
                      homeStrings.favoritesRemovedToast,
                    );
                  },
                  child: tile,
                );
              },
            ),
    );
  }
}
