import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/localization/sections/home_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_title.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/home/widgets/home_location.dart';
import 'package:recommendation_app/features/home/widgets/home_uv_index.dart';
import 'package:recommendation_app/features/home/widgets/home_recommendation_card.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _homePreviewLimit = 8;

  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<HomeLocationProvider>().fetchLocation();
        context.read<RecommendationProvider>().fetchActiveSunscreens();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final clamped = _scrollController.offset.clamp(0.0, 40.0);
    if (clamped != _scrollOffset) {
      setState(() {
        _scrollOffset = clamped;
      });
    }
  }

  String _getGreeting(HomeStrings homeStrings) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return homeStrings.greetingMorning;
    } else if (hour >= 12 && hour < 15) {
      return homeStrings.greetingAfternoon;
    } else if (hour >= 15 && hour < 18) {
      return homeStrings.greetingEvening;
    } else {
      return homeStrings.greetingNight;
    }
  }

  Widget _buildProductGrid(
    List<Map<String, dynamic>> products,
    bool isLoading,
  ) {
    if (isLoading && products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    final visibleProducts = products.take(_homePreviewLimit).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final product = visibleProducts[index];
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
        AppSpacing.v16,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _ViewAllProductsButton(
            onTap: () => context.push(AppRouter.productsPath),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeStrings = context.l10n.home;
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final location = context.watch<HomeLocationProvider>();
    final recommendation = context.watch<RecommendationProvider>();

    // Ambil daftar 8 sunscreen etalase Beranda yang diprioritaskan & bervariasi sesuai UV Indeks
    final allSunscreens = recommendation.getHomeShowcaseSunscreens(
      location.uvIndex,
      limit: _homePreviewLimit,
    );

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: _getGreeting(homeStrings),
        scrollOffset: _scrollOffset,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 16, bottom: 124),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: AppContainer(
                color: context.colors.primaryContainer,
                borderRadius: AppRadius.br32,
                padding: EdgeInsets.zero,
                showShadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [const HomeLocation(), const HomeUVIndex()],
                ),
              ),
            ),
            AppSpacing.v32,

            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: AppTitleAction.none(
                title: homeStrings.productListTitle,
                subtitle: homeStrings.productListSubtitle,
              ),
            ),
            AppSpacing.v16,

            _buildProductGrid(
              allSunscreens,
              recommendation.isLoading,
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewAllProductsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewAllProductsButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surfaceContainerLowest,
      borderRadius: AppRadius.br24,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.br24,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: AppRadius.br24,
            border: Border.all(
              color: context.colors.outline.withValues(alpha: 0.14),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.home.viewAllProducts,
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight02,
                color: context.colors.onSurface,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
