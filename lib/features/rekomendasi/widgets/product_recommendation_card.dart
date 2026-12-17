import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/localization/sections/recommendation_strings.dart';
import 'package:recommendation_app/core/utils/product_asset_util.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';

class ProductRecommendationCard extends StatefulWidget {
  final String brandName;
  final String productName;
  final String bpomNumber;
  final String category;
  final String usageTime;
  final double matchScore;
  final String recommendationCategory;
  final double? uvScore;
  final double? skinTypeScore;
  final double? activityScore;
  final double? skinConcernScore;
  final double? textureScore;
  final double? finishScore;
  final double? sUv;
  final double? sSkin;
  final double? sActivity;
  final double? sConcern;
  final double? sTexture;
  final double? sFinish;
  final Map<String, double>? contributions;
  final int? spf;
  final String? paGrade;
  final String? sunscreenType;
  final String? texture;
  final String? finish;
  final double? penalty;
  final bool? isRoutine;
  final String? mode;
  final String? productCode;

  const ProductRecommendationCard({
    super.key,
    required this.brandName,
    required this.productName,
    required this.bpomNumber,
    required this.category,
    required this.usageTime,
    required this.matchScore,
    required this.recommendationCategory,
    this.uvScore,
    this.skinTypeScore,
    this.activityScore,
    this.skinConcernScore,
    this.textureScore,
    this.finishScore,
    this.sUv,
    this.sSkin,
    this.sActivity,
    this.sConcern,
    this.sTexture,
    this.sFinish,
    this.contributions,
    this.spf,
    this.paGrade,
    this.sunscreenType,
    this.texture,
    this.finish,
    this.penalty,
    this.isRoutine,
    this.mode,
    this.productCode,
  });

  @override
  State<ProductRecommendationCard> createState() =>
      _ProductRecommendationCardState();
}

class _ProductRecommendationCardState extends State<ProductRecommendationCard> {
  Color _getBrandColor(String brand) {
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
    int hash = 5381;
    for (final c in brand.toLowerCase().codeUnits) {
      hash = ((hash << 5) + hash + c) & 0x7FFFFFFF;
    }
    return accents[hash % accents.length];
  }

  String _cleanProductName(String name) {
    final regex = RegExp(
      r'\s*(?:SPF\s*\d+\+?|\bPA\+{1,4}\b).*$',
      caseSensitive: false,
    );
    final cleaned = name.replaceAll(regex, '').trim();
    return cleaned.isNotEmpty ? cleaned : name;
  }


  Color get _recommendationCategoryColor {
    return switch (widget.recommendationCategory.toLowerCase()) {
      'highly_recommended' => AppColors.success,
      'recommended' => AppColors.accentBlue,
      'fairly_suitable' => AppColors.accentOrange,
      _ => AppColors.info,
    };
  }

  int get _starCount {
    return switch (widget.recommendationCategory.toLowerCase()) {
      'highly_recommended' => 4,
      'recommended' => 3,
      'fairly_suitable' => 2,
      _ => 1,
    };
  }

  Widget _buildStars(BuildContext context) {
    final filled = _starCount;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: List.generate(4, (index) {
        final isFilled = index < filled;
        return Icon(
          Icons.star_rounded,
          color: isFilled ? AppColors.accentAmber : context.colors.onSurfaceVariant.withValues(alpha: 0.2),
          size: 18,
        );
      }),
    );
  }

  String _formatUsageTime(String time, {required bool isEn}) {
    final lower = time.toLowerCase();
    if (lower == 'morning_day' ||
        lower == 'morning_and_night' ||
        lower == 'night') {
      return RecommendationStrings(isEn: isEn).usageTimeBadge(lower);
    }
    return time.replaceAll('_', ' ').split(' ').map((w) {
      if (w.isEmpty) return '';
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
  }

  void _showBreakdownSheet(BuildContext context) {
    final l10n = context.l10nRead;
    final recStrings = l10n.recommendation;
    final brandColor = _getBrandColor(widget.brandName);

    final isRoutineMode = widget.isRoutine ??
        (widget.mode == 'routine' || (widget.sTexture != null && widget.sTexture! > 0));

    // Bobot maksimal kriteria aktif (Dual Mode)
    final double maxUv = isRoutineMode ? 0.0 : (25.0 / 0.90); // 27.78%
    final double maxSkin = isRoutineMode ? (25.0 / 0.75) : (25.0 / 0.90); // 33.33% / 27.78%
    final double maxActivity = isRoutineMode ? (20.0 / 0.75) : (20.0 / 0.90); // 26.67% / 22.22%
    final double maxConcern = isRoutineMode ? (10.0 / 0.75) : (10.0 / 0.90); // 13.33% / 11.11%
    final double maxTexture = isRoutineMode ? (10.0 / 0.75) : 0.0; // 13.33% / 0%
    final double maxFinish = isRoutineMode ? (10.0 / 0.75) : (10.0 / 0.90); // 13.33% / 11.11%

    // Menghitung poin kontribusi terbobot kriteria
    double calcScore(double? sValue, double? rawScoreValue, double maxWeight) {
      if (sValue != null) {
        return (sValue * maxWeight).clamp(0.0, maxWeight);
      }
      if (rawScoreValue != null) {
        return rawScoreValue.clamp(0.0, maxWeight);
      }
      return maxWeight;
    }

    final uv = calcScore(widget.sUv, widget.uvScore, maxUv);
    final skinType = calcScore(widget.sSkin, widget.skinTypeScore, maxSkin);
    final activity = calcScore(widget.sActivity, widget.activityScore, maxActivity);
    final concern = calcScore(widget.sConcern, widget.skinConcernScore, maxConcern);
    final texture = calcScore(widget.sTexture, widget.textureScore, maxTexture);
    final finish = calcScore(widget.sFinish, widget.finishScore, maxFinish);
    final finalScore = widget.matchScore;
    final contribs = widget.contributions;

    // Hitung persentase kontribusi relatif K_ij (Persamaan 2) untuk visual mini stacked bar
    double getContrib(String key, double score) {
      if (contribs != null && contribs.containsKey(key)) {
        return contribs[key]!;
      }
      return finalScore > 0 ? (score / finalScore) * 100 : 0.0;
    }

    final criteria = isRoutineMode
        ? [
            (
              icon: HugeIcons.strokeRoundedDroplet,
              color: AppColors.accentPurple,
              label: recStrings.contribSkinType,
              weight: '33.3%',
              maxScore: maxSkin,
              score: skinType,
              pct: getContrib('skinType', skinType),
              matchDegree: widget.sSkin,
            ),
            (
              icon: HugeIcons.strokeRoundedActivity01,
              color: AppColors.accentBlue,
              label: recStrings.contribDailyActivity,
              weight: '26.7%',
              maxScore: maxActivity,
              score: activity,
              pct: getContrib('activity', activity),
              matchDegree: widget.sActivity,
            ),
            (
              icon: HugeIcons.strokeRoundedAlert01,
              color: AppColors.accentOrange,
              label: recStrings.contribSkinCondition,
              weight: '13.3%',
              maxScore: maxConcern,
              score: concern,
              pct: getContrib('skinConcern', concern),
              matchDegree: widget.sConcern,
            ),
            (
              icon: HugeIcons.strokeRoundedSparkles,
              color: AppColors.accentTeal,
              label: recStrings.contribProductTexture,
              weight: '13.3%',
              maxScore: maxTexture,
              score: texture,
              pct: getContrib('texture', texture),
              matchDegree: widget.sTexture,
            ),
            (
              icon: HugeIcons.strokeRoundedCircle,
              color: AppColors.accentPink,
              label: recStrings.contribFinish,
              weight: '13.3%',
              maxScore: maxFinish,
              score: finish,
              pct: getContrib('finish', finish),
              matchDegree: widget.sFinish,
            ),
          ]
        : [
            (
              icon: HugeIcons.strokeRoundedSun02,
              color: AppColors.accentAmber,
              label: recStrings.contribUvProtection,
              weight: '27.8%',
              maxScore: maxUv,
              score: uv,
              pct: getContrib('uv', uv),
              matchDegree: widget.sUv,
            ),
            (
              icon: HugeIcons.strokeRoundedDroplet,
              color: AppColors.accentPurple,
              label: recStrings.contribSkinType,
              weight: '27.8%',
              maxScore: maxSkin,
              score: skinType,
              pct: getContrib('skinType', skinType),
              matchDegree: widget.sSkin,
            ),
            (
              icon: HugeIcons.strokeRoundedActivity01,
              color: AppColors.accentBlue,
              label: recStrings.contribDailyActivity,
              weight: '22.2%',
              maxScore: maxActivity,
              score: activity,
              pct: getContrib('activity', activity),
              matchDegree: widget.sActivity,
            ),
            (
              icon: HugeIcons.strokeRoundedAlert01,
              color: AppColors.accentOrange,
              label: recStrings.contribSkinCondition,
              weight: '11.1%',
              maxScore: maxConcern,
              score: concern,
              pct: getContrib('skinConcern', concern),
              matchDegree: widget.sConcern,
            ),
            (
              icon: HugeIcons.strokeRoundedCircle,
              color: AppColors.accentPink,
              label: recStrings.contribFinish,
              weight: '11.1%',
              maxScore: maxFinish,
              score: finish,
              pct: getContrib('finish', finish),
              matchDegree: widget.sFinish,
            ),
          ];

    AppBottomSheet.show(
      context: context,
      showHandle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ─────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 74,
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: brandColor.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ProductAssetHelper.buildImage(
                  productCode: widget.productCode,
                  productName: widget.productName,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(
                      Icons.shield_outlined,
                      size: 24,
                      color: brandColor,
                    ),
                  ),
                ),
              ),
              AppSpacing.h16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.brandName.toUpperCase(),
            style: context.text.labelSmall?.copyWith(
              color: brandColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          AppSpacing.v4,
          Text(
            _cleanProductName(widget.productName),
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colors.onSurface,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.v20,

          // ── Total Skor Card ─────────────────────────────
          AppContainer(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            borderRadius: AppRadius.br24,
            color: brandColor,
            opacity: 0.08,
            showBorder: false,
            showShadow: false,
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: (finalScore / 100).clamp(0.0, 1.0),
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor:
                            context.colors.outline.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(brandColor),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${finalScore.toInt()}',
                          style: context.text.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: brandColor,
                            height: 1,
                          ),
                        ),
                        Text(
                          '%',
                          style: context.text.labelSmall?.copyWith(
                            color: brandColor.withValues(alpha: 0.8),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                AppSpacing.h20,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recStrings.cardMatchTitle,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.onSurface,
                        ),
                      ),
                      AppSpacing.v4,
                      Text(
                        isRoutineMode
                            ? recStrings.cardMatchDescRoutine
                            : recStrings.cardMatchDescToday,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.outline,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.v20,

          // ── Mini stacked bar (visual ikhtisar 5 kriteria) ─────────
          ClipRRect(
            borderRadius: AppRadius.br8,
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final c in criteria)
                    Flexible(
                      flex: (c.pct * 10).toInt().clamp(1, 1000),
                      child: Container(color: c.color),
                    ),
                ],
              ),
            ),
          ),
          AppSpacing.v20,

          // ── Label Seksi ─────────────────────────────────
          Text(
            recStrings.cardContributionHeader,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.outline,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          AppSpacing.v12,

          // ── Daftar Kriteria ──────────────────────────────
          for (int i = 0; i < criteria.length; i++) ...[
            _buildBreakdownItem(
              context: context,
              icon: criteria[i].icon,
              iconColor: criteria[i].color,
              title: criteria[i].label,
              rawScore: criteria[i].score,
              maxScore: criteria[i].maxScore,
              contributionPct: criteria[i].pct,
              matchDegree: criteria[i].matchDegree,
            ),
            if (i < criteria.length - 1)
              const AppDivider.dashed(
                  indent: 0, endIndent: 0, thickness: 0.6),
          ],

          AppSpacing.v16,
          const AppDivider.dashed(indent: 0, endIndent: 0, thickness: 0.8),
          AppSpacing.v12,

          // ── Info Tambahan ────────────────────────────────
          if (!isRoutineMode && (widget.spf != null || widget.paGrade != null)) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  recStrings.cardProtectionSpecs,
                  style: context.text.labelLarge?.copyWith(
                      color: context.colors.outline),
                ),
                Text(
                  'SPF ${widget.spf ?? 30} · ${widget.paGrade ?? 'PA+++'}',
                  style: context.text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colors.onSurface),
                ),
              ],
            ),
            AppSpacing.v8,
          ],
          if (!isRoutineMode) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  recStrings.cardUsageTime,
                  style: context.text.labelLarge?.copyWith(
                      color: context.colors.outline),
                ),
                Text(
                  _formatUsageTime(widget.usageTime, isEn: l10n.isEnglish),
                  style: context.text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colors.onSurface),
                ),
              ],
            ),
            AppSpacing.v8,
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                recStrings.cardBpomNumber,
                style: context.text.labelLarge?.copyWith(
                    color: context.colors.outline),
              ),
              Text(
                widget.bpomNumber,
                style: context.text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colors.onSurface),
              ),
            ],
          ),
          AppSpacing.v24,

          // ── Tutup ────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor:
                    context.colors.primary.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.br16),
              ),
              child: Text(
                recStrings.cardCloseDetail,
                style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem({
    required BuildContext context,
    required dynamic icon,
    required Color iconColor,
    required String title,
    required double rawScore,
    required double maxScore,
    required double contributionPct,
    double? matchDegree,
  }) {
    // Derajat pemenuhan kriteria (0.0 s.d 1.0) untuk panjang visual progress bar
    final double degree = matchDegree ??
        (maxScore > 0 ? (rawScore / maxScore).clamp(0.0, 1.0) : 0.0);
    final double barFill = degree.clamp(0.0, 1.0);

    // Format nilai poin kontribusi: jika bulat misal '+25%', jika desimal misal '+27.8%'
    String formatContribution(double score) {
      if (score <= 0.05) return '+0%';
      if ((score - score.round()).abs() < 0.05) {
        return '+${score.round()}%';
      }
      return '+${score.toStringAsFixed(1)}%';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Icon bulat
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: HugeIcon(icon: icon, color: iconColor, size: 18),
          ),
          AppSpacing.h12,
          // Label + bar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: context.text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurface,
                      ),
                    ),
                    Text(
                      formatContribution(rawScore),
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: iconColor,
                      ),
                    ),
                  ],
                ),
                AppSpacing.v4,
                ClipRRect(
                  borderRadius: AppRadius.br8,
                  child: LinearProgressIndicator(
                    value: barFill,
                    minHeight: 6,
                    backgroundColor:
                        context.colors.outline.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brandColor = _getBrandColor(widget.brandName);

    return AppContainer(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.br24,
      showShadow: false,
      child: InkWell(
        onTap: () => _showBreakdownSheet(context),
        borderRadius: AppRadius.br24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Body: brand, nama produk, ilustrasi kategori ─────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.brandName.toUpperCase(),
                          style: context.text.labelSmall?.copyWith(
                            color: brandColor,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        AppSpacing.v4,
                        Text(
                          _cleanProductName(widget.productName),
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colors.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.spf != null || widget.texture != null) ...[
                          AppSpacing.v4,
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (widget.spf != null || widget.paGrade != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentAmber.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'SPF ${widget.spf ?? 30} · ${widget.paGrade ?? 'PA+++'}',
                                    style: context.text.labelSmall?.copyWith(
                                      color: AppColors.accentAmber,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              if (widget.texture != null && widget.texture!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: context.colors.outline.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    widget.texture!.toUpperCase(),
                                    style: context.text.labelSmall?.copyWith(
                                      color: context.colors.outline,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSpacing.h16,
                  // Nilai skor kecocokan (e.g. 90%)
                  AppContainer(
                    width: 52,
                    height: 52,
                    color: brandColor,
                    opacity: 0.08,
                    showBorder: false,
                    showShadow: false,
                    borderRadius: BorderRadius.circular(16),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.center,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${widget.matchScore.toInt()}',
                            style: context.text.titleLarge?.copyWith(
                              color: brandColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          TextSpan(
                            text: '%',
                            style: context.text.labelSmall?.copyWith(
                              color: brandColor.withValues(alpha: 0.8),
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Divider edge-to-edge: diletakkan di luar Padding, bukan di dalamnya
            const AppDivider.dashed(indent: 0, endIndent: 0, thickness: 1),

            // ── Footer: kategori (warna brand) + tingkat kecocokan ────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Kategori rekomendasi
                  AppContainer(
                    width: null,
                    showBorder: false,
                    showShadow: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    color: _recommendationCategoryColor,
                    opacity: 0.12,
                    borderRadius: BorderRadius.circular(6),
                    child: Text(
                      context.l10n.recommendation
                          .matchCategoryLabel(widget.recommendationCategory)
                          .toUpperCase(),
                      style: context.text.labelSmall?.copyWith(
                        color: _recommendationCategoryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
 
                  // Rating bintang
                  _buildStars(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
