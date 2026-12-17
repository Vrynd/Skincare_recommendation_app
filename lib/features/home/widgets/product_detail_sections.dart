import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/utils/product_asset_util.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/home/models/product_detail.dart';
import 'package:recommendation_app/features/home/provider/bookmark_provider.dart';

class ProductDetailStickyTopBar extends StatelessWidget {
  final ProductDetailModel product;
  final VoidCallback onBackTap;

  const ProductDetailStickyTopBar({
    super.key,
    required this.product,
    required this.onBackTap,
  });

  void _copyBpom(BuildContext context) {
    final bpom = product.bpomNumber;
    if (bpom == '-') return;
    Clipboard.setData(ClipboardData(text: bpom));
    AppSnackBar.showSuccess(
      context,
      context.l10nRead.home.bpomCopied(bpom),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeColor =
        isDark ? const Color(0xFF3FC07A) : const Color(0xFF247B50);
    final bpom = product.bpomNumber;
    final isBookmarked = context.select<BookmarkProvider, bool>(
      (provider) => provider.isBookmarked(product.productId),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _GlassSurface(
          width: 44,
          height: 44,
          borderRadius: BorderRadius.circular(22),
          onTap: onBackTap,
          child: Center(
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedArrowLeft02,
              color: context.colors.onSurface,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: _GlassSurface(
                  height: 44,
                  borderRadius: BorderRadius.circular(22),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onTap: bpom == '-' ? null : () => _copyBpom(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 16,
                        color: badgeColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'BPOM $bpom',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium?.copyWith(
                            color: context.colors.onSurface,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (bpom != '-') ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.copy_rounded,
                          size: 13,
                          color: context.colors.outline,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _GlassSurface(
                width: 44,
                height: 44,
                borderRadius: BorderRadius.circular(22),
                onTap: product.productId.isEmpty
                    ? null
                    : () => context
                        .read<BookmarkProvider>()
                        .toggleBookmark(product.productId),
                child: Center(
                  child: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    size: 20,
                    color: isBookmarked
                        ? const Color(0xFFF59E0B)
                        : context.colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProductDetailHeroImage extends StatelessWidget {
  final ProductDetailModel product;
  final double height;

  const ProductDetailHeroImage({
    super.key,
    required this.product,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Container(
        color: product.brandColor.withValues(alpha: 0.06),
        child: ProductAssetHelper.buildImage(
          productCode: product.productCode,
          productName: product.productName,
          imageUrl: product.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _ProductDetailPlaceholder(
            brandColor: product.brandColor,
            texture: product.texture,
          ),
        ),
      ),
    );
  }
}

class ProductIdentitySegment extends StatelessWidget {
  final ProductDetailModel product;

  const ProductIdentitySegment({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return _SegmentedCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.brandName.toUpperCase(),
            style: context.text.labelMedium?.copyWith(
              color: product.brandColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          AppSpacing.v8,
          Text(
            product.productName,
            style: context.text.titleLarge?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w700,
              height: 1.28,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductSpecsSegment extends StatelessWidget {
  final ProductDetailModel product;

  const ProductSpecsSegment({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final homeStrings = context.l10n.home;
    final dividerColor = context.colors.outline.withValues(alpha: 0.1);

    return _SegmentedCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SpecColumn(
                  label: homeStrings.specSunscreenType,
                  value: product.sunscreenTypeLabel,
                ),
              ),
              Container(width: 1, height: 36, color: dividerColor),
              Expanded(
                child: _SpecColumn(
                  label: homeStrings.specSpfLevel,
                  value: 'SPF ${product.spf}',
                ),
              ),
              Container(width: 1, height: 36, color: dividerColor),
              Expanded(
                child: _SpecColumn(
                  label: homeStrings.specPaGrade,
                  value: product.paGrade,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, thickness: 1, color: dividerColor),
          ),
          _KeyValueRow(
            label: homeStrings.specTexture,
            value: product.textureLabel,
          ),
          const SizedBox(height: 12),
          _KeyValueRow(
            label: homeStrings.specFinish,
            value: product.finishLabel,
          ),
        ],
      ),
    );
  }
}

class ProductClaimsSegment extends StatelessWidget {
  final ProductDetailModel product;

  const ProductClaimsSegment({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final claims = <({String label, bool value})>[
      (label: 'Water Resistant', value: product.isWaterResistant),
      (label: 'Very Water Resistant', value: product.isVeryWaterResistant),
      (label: 'Non-Comedogenic', value: product.isNonComedogenic),
      (label: 'Oil Free', value: product.isOilFree),
    ];

    return _SegmentedCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.home.claimsTitle,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          AppSpacing.v8,
          for (int i = 0; i < claims.length; i++) ...[
            _ClaimRow(label: claims[i].label, isSupported: claims[i].value),
            if (i < claims.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: context.colors.outline.withValues(alpha: 0.08),
              ),
          ],
        ],
      ),
    );
  }
}

class ProductSkinFitSegment extends StatelessWidget {
  final ProductDetailModel product;

  const ProductSkinFitSegment({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final homeStrings = l10n.home;
    final skinTypes = product.localizedSkinTypes(isEn: l10n.isEnglish);
    final skinConcerns = product.localizedSkinConcerns(isEn: l10n.isEnglish);

    return _SegmentedCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            homeStrings.suitableSkinTypesTitle,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (skinTypes.isEmpty)
            Text(
              '-',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.outline,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skinTypes
                  .map(
                    (label) => _TintedCapsuleChip(
                      label: label,
                      tone: _CapsuleTone.skinType,
                    ),
                  )
                  .toList(),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: context.colors.outline.withValues(alpha: 0.08),
            ),
          ),
          Text(
            homeStrings.skinConcernsTitle,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (skinConcerns.isEmpty)
            Text(
              homeStrings.skinConcernsEmpty,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.outline,
                height: 1.45,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skinConcerns
                  .map(
                    (label) => _TintedCapsuleChip(
                      label: label,
                      tone: _CapsuleTone.skinConcern,
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class ProductIngredientsSegment extends StatelessWidget {
  final ProductDetailModel product;

  const ProductIngredientsSegment({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final homeStrings = context.l10n.home;
    final groups = <({
      String title,
      List<ProductIngredientItem> items,
      _CapsuleTone tone,
    })>[
      if (product.activeIngredients.isNotEmpty)
        (
          title: homeStrings.ingredientsActive,
          items: product.activeIngredients,
          tone: _CapsuleTone.activeIngredient,
        ),
      if (product.uvFilterIngredients.isNotEmpty)
        (
          title: homeStrings.ingredientsUvFilter,
          items: product.uvFilterIngredients,
          tone: _CapsuleTone.uvFilter,
        ),
      if (product.otherIngredients.isNotEmpty)
        (
          title: homeStrings.ingredientsOther,
          items: product.otherIngredients,
          tone: _CapsuleTone.neutral,
        ),
    ];

    final hasSensitive = product.ingredients.any((e) => e.isSensitiveNotice);

    return _SegmentedCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            homeStrings.ingredientsTitle,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (groups.isEmpty)
            Text(
              homeStrings.ingredientsEmpty,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.outline,
                height: 1.45,
              ),
            )
          else ...[
            for (int i = 0; i < groups.length; i++) ...[
              Text(
                groups[i].title,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.outline,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: groups[i].items
                    .map(
                      (item) => _TintedCapsuleChip(
                        label: item.name,
                        tone: item.isSensitiveNotice
                            ? _CapsuleTone.sensitiveNotice
                            : groups[i].tone,
                      ),
                    )
                    .toList(),
              ),
              if (i < groups.length - 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: context.colors.outline.withValues(alpha: 0.08),
                  ),
                ),
            ],
            if (hasSensitive) ...[
              const SizedBox(height: 14),
              Text(
                homeStrings.ingredientsAlertNote,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.outline,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SegmentedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SegmentedCard({
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      padding: padding,
      borderRadius: AppRadius.br24,
      showShadow: false,
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _GlassSurface extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double height;

  const _GlassSurface({
    required this.child,
    required this.borderRadius,
    required this.height,
    this.width,
    this.padding = EdgeInsets.zero,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: Container(
                padding: padding,
                alignment: width != null ? Alignment.center : null,
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            const Color(0xFF1E2019).withValues(alpha: 0.72),
                            const Color(0xFF151712).withValues(alpha: 0.56),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.84),
                            Colors.white.withValues(alpha: 0.66),
                          ],
                  ),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.16)
                        : Colors.white.withValues(alpha: 0.9),
                    width: 1.0,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecColumn extends StatelessWidget {
  final String label;
  final String value;

  const _SpecColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.outline,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _KeyValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.outline,
          ),
        ),
        Text(
          value,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ClaimRow extends StatelessWidget {
  final String label;
  final bool isSupported;

  const _ClaimRow({required this.label, required this.isSupported});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final positiveBg =
        isDark ? const Color(0xFF172A1D) : const Color(0xFFDCFAE5);
    final positiveText =
        isDark ? const Color(0xFF3FC07A) : const Color(0xFF04250E);
    final neutralBg = context.colors.outline.withValues(alpha: 0.08);
    final neutralText = context.colors.outline;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isSupported ? positiveBg : neutralBg,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              isSupported ? context.l10n.common.yes : context.l10n.common.no,
              style: context.text.labelSmall?.copyWith(
                color: isSupported ? positiveText : neutralText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _CapsuleTone {
  skinType,
  skinConcern,
  activeIngredient,
  uvFilter,
  sensitiveNotice,
  neutral,
}

class _TintedCapsuleChip extends StatelessWidget {
  final String label;
  final _CapsuleTone tone;

  const _TintedCapsuleChip({
    required this.label,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = _resolvePalette(context, isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: AppRadius.br16,
        border: Border.all(color: palette.border, width: 1),
      ),
      child: Text(
        label,
        style: context.text.bodySmall?.copyWith(
          color: palette.text,
          fontWeight:
              tone == _CapsuleTone.neutral ? FontWeight.w500 : FontWeight.w600,
        ),
      ),
    );
  }

  ({Color bg, Color border, Color text}) _resolvePalette(
    BuildContext context,
    bool isDark,
  ) {
    switch (tone) {
      case _CapsuleTone.skinType:
        return (
          bg: AppColors.accentPurple.withValues(alpha: isDark ? 0.16 : 0.10),
          border:
              AppColors.accentPurple.withValues(alpha: isDark ? 0.30 : 0.24),
          text: isDark ? const Color(0xFFD6CEFF) : const Color(0xFF4C3CB8),
        );
      case _CapsuleTone.skinConcern:
        return (
          bg: AppColors.accentOrange.withValues(alpha: isDark ? 0.16 : 0.12),
          border:
              AppColors.accentOrange.withValues(alpha: isDark ? 0.30 : 0.28),
          text: isDark ? const Color(0xFFFFC7A6) : const Color(0xFF9A3D12),
        );
      case _CapsuleTone.activeIngredient:
        return (
          bg: AppColors.accentTeal.withValues(alpha: isDark ? 0.16 : 0.12),
          border: AppColors.accentTeal.withValues(alpha: isDark ? 0.30 : 0.28),
          text: isDark ? const Color(0xFF9EE8DE) : const Color(0xFF0F5C54),
        );
      case _CapsuleTone.uvFilter:
        return (
          bg: AppColors.accentBlue.withValues(alpha: isDark ? 0.16 : 0.12),
          border: AppColors.accentBlue.withValues(alpha: isDark ? 0.30 : 0.28),
          text: isDark ? const Color(0xFFB3DEFF) : const Color(0xFF1D4ED8),
        );
      case _CapsuleTone.sensitiveNotice:
        return (
          bg: isDark ? const Color(0xFF2B210B) : const Color(0xFFFFFBEB),
          border: isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A),
          text: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E),
        );
      case _CapsuleTone.neutral:
        return (
          bg: context.colors.surfaceContainerLow.withValues(alpha: 0.65),
          border: context.colors.outline.withValues(alpha: 0.12),
          text: context.colors.onSurface,
        );
    }
  }
}

class _ProductDetailPlaceholder extends StatelessWidget {
  final Color brandColor;
  final String texture;

  const _ProductDetailPlaceholder({
    required this.brandColor,
    required this.texture,
  });

  @override
  Widget build(BuildContext context) {
    final displayTexture =
        texture.trim().isNotEmpty ? texture.toUpperCase() : 'SUNSCREEN';

    return Container(
      color: brandColor.withValues(alpha: 0.08),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 18,
              decoration: BoxDecoration(
                color: brandColor.withValues(alpha: 0.25),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
                border: Border.all(
                  color: brandColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
            Container(
              width: 62,
              height: 92,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(14),
                  top: Radius.circular(4),
                ),
                border: Border.all(
                  color: brandColor.withValues(alpha: 0.28),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.wb_sunny_rounded,
                    size: 22,
                    color: brandColor.withValues(alpha: 0.8),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    displayTexture,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: brandColor.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
