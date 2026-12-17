import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/home/models/product_detail.dart';
import 'package:recommendation_app/features/home/widgets/product_detail_sections.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final Map<String, dynamic>? initialProduct;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Map<String, dynamic>? _productMap;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _productMap = widget.initialProduct;
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureProductLoaded());
  }

  Future<void> _ensureProductLoaded() async {
    if (!mounted) return;
    final provider = context.read<RecommendationProvider>();
    final cached = provider.findSunscreenById(widget.productId);
    final current = _productMap ?? cached;

    if (current != null &&
        current.containsKey('bpom_number') &&
        current.containsKey('ingredients')) {
      if (_productMap == null) {
        setState(() => _productMap = current);
      }
      return;
    }

    setState(() => _isLoading = true);
    final fetched = await provider.fetchSunscreenById(widget.productId);
    if (!mounted) return;
    setState(() {
      _productMap = fetched ?? current;
      _isLoading = false;
    });
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.homePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecommendationProvider>();
    final resolvedMap =
        _productMap ?? provider.findSunscreenById(widget.productId);

    if (_isLoading && resolvedMap == null) {
      return AppScaffold(
        backgroundColor: context.colors.lightBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (resolvedMap == null) {
      return AppScaffold(
        backgroundColor: context.colors.lightBackground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NavigationCircleButton(
                  size: 44,
                  onTap: _handleBack,
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowLeft02,
                    color: context.colors.onSurface,
                    size: 22,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AppEmptyState(
                      icon: HugeIcons.strokeRoundedAlertCircle,
                      title: context.l10n.home.detailNotFoundTitle,
                      description: context.l10n.home.detailNotFoundDesc,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final product = ProductDetailModel.fromMap(resolvedMap);
    final mediaPadding = MediaQuery.of(context).padding;
    final screenWidth = MediaQuery.of(context).size.width;
    final heroHeight = (screenWidth * 0.68).clamp(220.0, 275.0);
    const double heroOverlap = 24.0;

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: mediaPadding.bottom + 28,
            ),
            child: Stack(
              children: [
                ProductDetailHeroImage(
                  product: product,
                  height: heroHeight,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    heroHeight - heroOverlap,
                    20,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductIdentitySegment(product: product),
                      AppSpacing.v12,
                      ProductSpecsSegment(product: product),
                      AppSpacing.v12,
                      ProductClaimsSegment(product: product),
                      AppSpacing.v12,
                      ProductSkinFitSegment(product: product),
                      AppSpacing.v12,
                      ProductIngredientsSegment(product: product),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Sticky frosted-glass bar sejajar tepi 20px kartu di bawahnya
          Positioned(
            top: mediaPadding.top + 12,
            left: 20,
            right: 20,
            child: ProductDetailStickyTopBar(
              product: product,
              onBackTap: _handleBack,
            ),
          ),
        ],
      ),
    );
  }
}
