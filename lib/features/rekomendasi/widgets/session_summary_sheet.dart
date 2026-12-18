import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/localization/sections/recommendation_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';
import 'package:recommendation_app/features/rekomendasi/models/recommendation_result_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/services/recommendation_service.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/result_recommendation_helpers.dart';

typedef _ParamRowData = ({String title, String value, Color? valueColor});

/// Bottom sheet ringkasan sesi rekomendasi yang menampilkan produk teratas,
/// parameter sesi, serta akses cepat ke halaman hasil rekomendasi lengkap.
class SessionSummarySheet extends StatefulWidget {
  final String sessionId;
  final String? subtitle;
  final VoidCallback? onViewFullResults;
  final VoidCallback? onDeleteTap;

  const SessionSummarySheet({
    super.key,
    required this.sessionId,
    this.subtitle,
    this.onViewFullResults,
    this.onDeleteTap,
  });

  static Future<void> show({
    required BuildContext context,
    required String sessionId,
    String? subtitle,
    VoidCallback? onViewFullResults,
    VoidCallback? onDeleteTap,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    return AppBottomSheet.show(
      context: context,
      showHandle: true,
      wrapInScrollView: false,
      height: screenHeight * 0.80,
      padding: EdgeInsets.zero,
      child: SessionSummarySheet(
        sessionId: sessionId,
        subtitle: subtitle,
        onViewFullResults: onViewFullResults,
        onDeleteTap: onDeleteTap,
      ),
    );
  }

  @override
  State<SessionSummarySheet> createState() => _SessionSummarySheetState();
}

class _SessionSummarySheetState extends State<SessionSummarySheet> {
  bool _isLoading = true;
  Map<String, dynamic>? _details;
  List<SunscreenRecommendationItem> _topProducts = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetails();
    });
  }

  Future<void> _loadDetails() async {
    try {
      final service = RecommendationService();
      final results = await Future.wait([
        service.fetchSessionDetails(widget.sessionId),
        service.fetchSessionResults(widget.sessionId),
      ]);

      final details = results[0] as Map<String, dynamic>?;
      final rawProducts = results[1] as List<Map<String, dynamic>>;

      final seenIds = <String>{};
      final parsedProducts = <SunscreenRecommendationItem>[];
      for (final map in rawProducts) {
        final item = SunscreenRecommendationItem.fromJson(map);
        final key = item.productId.isNotEmpty
            ? item.productId
            : '${item.brandName}_${item.productName}';
        if (seenIds.add(key)) {
          parsedProducts.add(item);
        }
        if (parsedProducts.length >= 3) break;
      }

      if (mounted) {
        setState(() {
          _details = details;
          _topProducts = parsedProducts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<SunscreenRecommendationItem> get _skeletonProducts => const [
    SunscreenRecommendationItem(
      rankPosition: 1,
      productId: '',
      brandName: 'BRAND SUNSCREEN',
      productName: 'Nama Produk Rekomendasi Sunscreen Pertama',
      bpomNumber: '-',
      spf: 50,
      paGrade: 'PA++++',
      sunscreenType: 'chemical',
      matchScore: 95,
      recommendationCategory: 'highly_recommended',
      uvScore: 0,
      skinTypeScore: 0,
      activityScore: 0,
      skinConcernScore: 0,
      textureScore: 0,
      finishScore: 0,
      penalty: 0,
      contributions: {},
    ),
    SunscreenRecommendationItem(
      rankPosition: 2,
      productId: '',
      brandName: 'BRAND SUNSCREEN',
      productName: 'Nama Produk Rekomendasi Sunscreen Kedua',
      bpomNumber: '-',
      spf: 50,
      paGrade: 'PA++++',
      sunscreenType: 'hybrid',
      matchScore: 88,
      recommendationCategory: 'recommended',
      uvScore: 0,
      skinTypeScore: 0,
      activityScore: 0,
      skinConcernScore: 0,
      textureScore: 0,
      finishScore: 0,
      penalty: 0,
      contributions: {},
    ),
    SunscreenRecommendationItem(
      rankPosition: 3,
      productId: '',
      brandName: 'BRAND SUNSCREEN',
      productName: 'Nama Produk Rekomendasi Sunscreen Ketiga',
      bpomNumber: '-',
      spf: 45,
      paGrade: 'PA+++',
      sunscreenType: 'physical',
      matchScore: 82,
      recommendationCategory: 'recommended',
      uvScore: 0,
      skinTypeScore: 0,
      activityScore: 0,
      skinConcernScore: 0,
      textureScore: 0,
      finishScore: 0,
      penalty: 0,
      contributions: {},
    ),
  ];

  List<_ParamRowData> _skeletonParams(RecommendationStrings recStrings) => [
    (title: recStrings.skinTypeLabel, value: 'Kulit Kombinasi', valueColor: null),
    (title: recStrings.skinConcernsLabel, value: 'Kulit Berjerawat', valueColor: null),
    (title: recStrings.activityLabelTitle, value: 'Di Luar Ruangan', valueColor: null),
    (title: recStrings.finishLabel, value: 'Natural / Satin', valueColor: null),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recStrings = l10n.recommendation;
    final hasFooter =
        widget.onViewFullResults != null || widget.onDeleteTap != null;
    final isNotFound = !_isLoading && _details == null && _topProducts.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Header tetap (tampil sejak frame pertama) ──
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recStrings.summaryTitle,
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
              ),
              AppSpacing.v4,
              Text(
                widget.subtitle ?? recStrings.summarySubtitle,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.outline,
                  height: 1.4,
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

        // ── Konten utama: Skeleton / Error / Loaded ──
        Expanded(
          child: isNotFound
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        Text(
                          recStrings.summaryErrorTitle,
                          style: context.text.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          recStrings.summaryErrorDesc,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.outline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: _isLoading
                      ? Skeletonizer(
                          enabled: true,
                          child: _SummaryBodyContent(
                            topProductsHeader:
                                recStrings.summaryTopProductsHeader,
                            parametersHeader:
                                recStrings.summaryParametersHeader,
                            environmentHeader:
                                recStrings.summaryEnvironmentHeader,
                            avoidedIngredientsTitle:
                                recStrings.avoidedIngredientsTitle,
                            products: _skeletonProducts,
                            paramRows: _skeletonParams(recStrings),
                            envRows: const [],
                            avoidedIngredients: const [],
                            isSkeleton: true,
                          ),
                        )
                      : _buildLoadedContent(context),
                ),
        ),

        // ── Footer aksi tetap ──
        if (hasFooter)
          _SessionSummaryFooter(
            viewFullResultsLabel: recStrings.viewFullResults,
            onViewFullResults: widget.onViewFullResults == null
                ? null
                : () {
                    Navigator.pop(context);
                    widget.onViewFullResults?.call();
                  },
            onDeleteTap: widget.onDeleteTap == null
                ? null
                : () {
                    Navigator.pop(context);
                    widget.onDeleteTap?.call();
                  },
          ),
      ],
    );
  }

  Widget _buildLoadedContent(BuildContext context) {
    final l10n = context.l10n;
    final recStrings = l10n.recommendation;

    final session = _details?['session'] as Map<String, dynamic>? ?? {};
    final concerns = List<String>.from(_details?['concerns'] as List? ?? []);
    final ingredients = List<String>.from(
      _details?['ingredients'] as List? ?? [],
    );

    final skinDisplay = SkinTypeModel.getDisplay(
      (session['skin_types'] ?? {})['skin_type_name'] as String?,
      isEn: l10n.isEnglish,
    );

    final concernDisplay = concerns.isEmpty
        ? recStrings.noneConcernName
        : concerns.length <= 1
        ? SkinConcernModel.getDisplay(concerns.first, isEn: l10n.isEnglish)
        : '${SkinConcernModel.getDisplay(concerns.first, isEn: l10n.isEnglish)}, '
              '${SkinConcernModel.getDisplay(concerns[1], isEn: l10n.isEnglish)}';

    final rawActivity = session['activity'] as String?;
    final activityDisplay = recStrings.activityFromCode(
      rawActivity?.toLowerCase(),
    );

    final rawTexture = session['texture_preference'] as String?;
    final textureDisplay =
        const {
          'gel': 'Gel',
          'cream': 'Cream',
          'lotion': 'Lotion',
          'serum': 'Serum',
          'milk': 'Milk',
          'watery': 'Watery',
          'stick': 'Stick',
          'spray': 'Spray',
          'mist': 'Mist',
        }[rawTexture?.toLowerCase()] ??
        rawTexture;

    final rawFinish = session['finish_preference'] as String?;
    final finishDisplay =
        const {
          'matte': 'Matte',
          'dewy': 'Dewy / Glowy',
          'natural': 'Natural / Satin',
          'tone_up': 'Tone-Up',
        }[rawFinish?.toLowerCase()] ??
        rawFinish ??
        '-';

    final rawUv = session['uv_index'];
    final parsedUv = rawUv is num
        ? rawUv.toDouble()
        : double.tryParse(rawUv?.toString() ?? '');
    final rawRisk = (session['uv_risk_level'] as String?)?.trim();
    final uvRisk = parsedUv != null
        ? UVRiskLevel.fromIndex(parsedUv)
        : switch (rawRisk?.toLowerCase()) {
            'low' => UVRiskLevel.low,
            'moderate' => UVRiskLevel.moderate,
            'high' => UVRiskLevel.high,
            'very_high' || 'very high' => UVRiskLevel.veryHigh,
            'extreme' => UVRiskLevel.extreme,
            _ => null,
          };
    final riskDisplay = rawRisk != null && rawRisk.isNotEmpty
        ? recStrings.riskLevelDisplay(rawRisk.toLowerCase())
        : (uvRisk != null ? l10n.home.uvRiskName(uvRisk) : null);

    final loc = session['location_name'] as String?;
    final hasLocation = loc != null && loc.trim().isNotEmpty;
    final allergyStr = allergyDisplay(
      session['allergy_status'] as String?,
      isEn: l10n.isEnglish,
    );

    final paramRows = <_ParamRowData>[
      (title: recStrings.skinTypeLabel, value: skinDisplay, valueColor: null),
      (
        title: recStrings.skinConcernsLabel,
        value: concernDisplay,
        valueColor: null,
      ),
      if (rawActivity != null && rawActivity.trim().isNotEmpty)
        (
          title: recStrings.activityLabelTitle,
          value: activityDisplay,
          valueColor: null,
        ),
      if (textureDisplay != null && textureDisplay.trim().isNotEmpty)
        (
          title: recStrings.textureLabel,
          value: textureDisplay,
          valueColor: null,
        ),
      (title: recStrings.finishLabel, value: finishDisplay, valueColor: null),
      if (allergyStr != '-')
        (title: recStrings.allergyLabel, value: allergyStr, valueColor: null),
    ];

    final envRows = <_ParamRowData>[
      if (riskDisplay != null && riskDisplay != '-')
        (
          title: recStrings.riskCategoryLabel,
          value: riskDisplay,
          valueColor: uvRisk?.color,
        ),
      if (parsedUv != null)
        (
          title: recStrings.uvIndexLabel,
          value: 'UV ${parsedUv.toStringAsFixed(1)}',
          valueColor: uvRisk?.color,
        ),
      if (hasLocation)
        (title: recStrings.locationLabel, value: loc.trim(), valueColor: null),
    ];

    return _SummaryBodyContent(
      topProductsHeader: recStrings.summaryTopProductsHeader,
      parametersHeader: recStrings.summaryParametersHeader,
      environmentHeader: recStrings.summaryEnvironmentHeader,
      avoidedIngredientsTitle: recStrings.avoidedIngredientsTitle,
      products: _topProducts,
      paramRows: paramRows,
      envRows: envRows,
      avoidedIngredients: ingredients,
      isSkeleton: false,
    );
  }
}

class _SummaryBodyContent extends StatelessWidget {
  final String topProductsHeader;
  final String parametersHeader;
  final String environmentHeader;
  final String avoidedIngredientsTitle;
  final List<SunscreenRecommendationItem> products;
  final List<_ParamRowData> paramRows;
  final List<_ParamRowData> envRows;
  final List<String> avoidedIngredients;
  final bool isSkeleton;

  const _SummaryBodyContent({
    required this.topProductsHeader,
    required this.parametersHeader,
    required this.environmentHeader,
    required this.avoidedIngredientsTitle,
    required this.products,
    required this.paramRows,
    required this.envRows,
    required this.avoidedIngredients,
    required this.isSkeleton,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = context.colors.outline.withValues(alpha: 0.2);
    final headerStyle = context.text.labelSmall?.copyWith(
      color: context.colors.outline,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (products.isNotEmpty) ...[
          Text(topProductsHeader, style: headerStyle),
          AppSpacing.v8,
          _TopProductsCard(
            products: products,
            borderColor: borderColor,
            isSkeleton: isSkeleton,
          ),
          AppSpacing.v20,
        ],
        Text(parametersHeader, style: headerStyle),
        AppSpacing.v8,
        _SessionParametersCard(
          rows: paramRows,
          borderColor: borderColor,
        ),
        if (envRows.isNotEmpty) ...[
          AppSpacing.v20,
          Text(environmentHeader, style: headerStyle),
          AppSpacing.v8,
          _SessionParametersCard(
            rows: envRows,
            borderColor: borderColor,
          ),
        ],
        if (avoidedIngredients.isNotEmpty) ...[
          AppSpacing.v12,
          AppContainer(
            showShadow: false,
            borderColor: borderColor,
            borderRadius: AppRadius.br24,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  avoidedIngredientsTitle,
                  style: context.text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                AppSpacing.v12,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: avoidedIngredients
                      .map((n) => ingredientChip(context, n))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TopProductsCard extends StatelessWidget {
  final List<SunscreenRecommendationItem> products;
  final Color borderColor;
  final bool isSkeleton;

  const _TopProductsCard({
    required this.products,
    required this.borderColor,
    required this.isSkeleton,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      showShadow: false,
      borderColor: borderColor,
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < products.length; i++) ...[
            _SessionProductRow(
              item: products[i],
              rank: i + 1,
              isSkeleton: isSkeleton,
            ),
            if (i < products.length - 1)
              AppDivider.dashed(
                indent: 0,
                endIndent: 0,
                color: context.colors.outline.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }
}

class _SessionProductRow extends StatelessWidget {
  final SunscreenRecommendationItem item;
  final int rank;
  final bool isSkeleton;

  const _SessionProductRow({
    required this.item,
    required this.rank,
    this.isSkeleton = false,
  });

  String _cleanName(String name) {
    final regex = RegExp(
      r'\s*(?:SPF\s*\d+\+?|\bPA\+{1,4}\b).*$',
      caseSensitive: false,
    );
    final cleaned = name.replaceAll(regex, '').trim();
    return cleaned.isNotEmpty ? cleaned : name;
  }

  Color _scoreBadgeColor(double score) {
    if (score >= 85) return AppColors.success;
    if (score >= 70) return AppColors.accentBlue;
    return AppColors.accentOrange;
  }

  (Color bg, Color fg) _rankBadgeStyle(BuildContext context, int rank) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (rank) {
      1 => (
        AppColors.accentAmber.withValues(alpha: isDark ? 0.22 : 0.16),
        isDark ? AppColors.accentAmber : const Color(0xFFB45309),
      ),
      2 => (
        (isDark ? Colors.blueGrey.shade200 : AppColors.luxurySlate).withValues(
          alpha: isDark ? 0.18 : 0.12,
        ),
        isDark ? Colors.blueGrey.shade200 : AppColors.luxurySlate,
      ),
      3 => (
        AppColors.accentOrange.withValues(alpha: isDark ? 0.20 : 0.14),
        isDark ? AppColors.accentOrange : const Color(0xFFC25E00),
      ),
      _ => (
        context.colors.outline.withValues(alpha: 0.08),
        context.colors.outline,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final matchPct = item.matchScore.round();
    final (rankBg, rankFg) = _rankBadgeStyle(context, rank);
    final scoreColor = _scoreBadgeColor(item.matchScore);
    final canOpenDetail = !isSkeleton && item.productId.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: canOpenDetail
            ? () =>
                  context.push('${AppRouter.productDetailPath}/${item.productId}')
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: rankBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '#$rank',
                  style: context.text.labelMedium?.copyWith(
                    color: rankFg,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.brandName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.outline,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _cleanName(item.productName),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurface,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scoreColor.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      '$matchPct%',
                      style: context.text.labelMedium?.copyWith(
                        color: scoreColor,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (canOpenDetail) ...[
                    const SizedBox(width: 4),
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      size: 16,
                      color: context.colors.outline.withValues(alpha: 0.55),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionParametersCard extends StatelessWidget {
  final List<_ParamRowData> rows;
  final Color borderColor;

  const _SessionParametersCard({
    required this.rows,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      showShadow: false,
      borderColor: borderColor,
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      rows[i].title,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.outline,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 6,
                    child: Text(
                      rows[i].value,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: rows[i].valueColor ?? context.colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i < rows.length - 1)
              AppDivider.dashed(
                indent: 0,
                endIndent: 0,
                color: context.colors.outline.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }
}

class _SessionSummaryFooter extends StatelessWidget {
  final String viewFullResultsLabel;
  final VoidCallback? onViewFullResults;
  final VoidCallback? onDeleteTap;

  const _SessionSummaryFooter({
    required this.viewFullResultsLabel,
    this.onViewFullResults,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Row(
        spacing: 12,
        children: [
          if (onDeleteTap != null)
            Material(
              color: context.colors.error.withValues(alpha: 0.08),
              borderRadius: AppRadius.br16,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onDeleteTap,
                borderRadius: AppRadius.br16,
                child: SizedBox(
                  width: 52,
                  height: 52,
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
          if (onViewFullResults != null)
            Expanded(
              child: AppButton.primary(
                title: viewFullResultsLabel,
                height: 52,
                borderRadius: AppRadius.br16,
                onTap: onViewFullResults,
              ),
            ),
        ],
      ),
    );
  }
}
