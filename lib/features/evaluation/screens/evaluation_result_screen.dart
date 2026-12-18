import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/utils/product_asset_util.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/provider/evaluation_provider.dart';

/// Halaman hasil Evaluasi Kecocokan Produk Sunscreen pengguna.
/// Urutan:
/// 1. Info Produk (collapse by default, tanpa thumbnail)
/// 2. Skor Kecocokan (gaya fintech: angka besar, badge kategori, bar segmen & jumlah kriteria sesuai)
/// 3. Perbandingan Kriteria
/// 4. Alternatif Produk (bila skor < 80% dan ada kandidat lebih cocok)
class EvaluationResultScreen extends StatefulWidget {
  const EvaluationResultScreen({super.key});

  @override
  State<EvaluationResultScreen> createState() => _EvaluationResultScreenState();
}

class _EvaluationResultScreenState extends State<EvaluationResultScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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
      setState(() => _scrollOffset = clamped);
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.homePath);
    }
  }

  Color _verdictColor(EvaluationVerdict verdict) {
    return switch (verdict) {
      EvaluationVerdict.highlySuitable => AppColors.success,
      EvaluationVerdict.suitable => AppColors.accentBlue,
      EvaluationVerdict.fairlySuitable => AppColors.accentOrange,
      EvaluationVerdict.reconsider => AppColors.accentRed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final evalStrings = l10n.evaluation;
    final result = context.watch<EvaluationProvider>().latestResult;

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: evalStrings.resultTitle,
        scrollOffset: _scrollOffset,
        leadingWidth: 66,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: NavigationCircleButton(
              size: 48,
              onTap: _handleBack,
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
        child: result == null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: AppEmptyState(
                    icon: HugeIcons.strokeRoundedSecurityCheck,
                    title: evalStrings.resultEmptyTitle,
                    description: evalStrings.resultEmptyDesc,
                  ),
                ),
              )
            : ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // ── 1. Info Produk (Collapse by default, tanpa thumbnail) ──
                  _CollapsibleProductInfoCard(
                    product: result.product,
                    onDetailTap: () => context.push(
                      '${AppRouter.productDetailPath}/${result.product.productId}',
                      extra: result.product.toProductDetailMap(),
                    ),
                  ),
                  AppSpacing.v12,

                  // ── 2. Skor Kecocokan (Gaya Fintech) ──
                  _FintechScoreCard(
                    result: result,
                    verdictColor: _verdictColor(result.verdict),
                  ),
                  AppSpacing.v20,

                  // ── 3. Perbandingan Kriteria ──
                  _SectionLabel(evalStrings.criteriaBreakdownHeader),
                  AppSpacing.v8,
                  _CriteriaBreakdownCard(result: result),

                  // ── 4. Alternatif Produk ──
                  if (result.alternatives.isNotEmpty) ...[
                    AppSpacing.v20,
                    _SectionLabel(evalStrings.alternativesHeader),
                    AppSpacing.v4,
                    Text(
                      evalStrings.alternativesSubtitle,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.outline,
                        height: 1.4,
                      ),
                    ),
                    AppSpacing.v12,
                    ...result.alternatives.map(
                      (alt) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AlternativeProductCard(
                          alternative: alt,
                          verdictColor: _verdictColor(alt.verdict),
                          verdictText: evalStrings.verdictLabel(alt.verdict),
                          onTap: () => context.push(
                            '${AppRouter.productDetailPath}/${alt.product.productId}',
                            extra: alt.product.toProductDetailMap(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.text.labelSmall?.copyWith(
        color: context.colors.outline,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.9,
      ),
    );
  }
}

/// Kartu Info Produk terpisah yang collapse secara default.
/// Saat collapse hanya menampilkan brand + nama produk (tanpa thumbnail).
/// Saat expand menampilkan SPF, PA Grade, Tekstur, dan Finish.
class _CollapsibleProductInfoCard extends StatefulWidget {
  final EvaluationProduct product;
  final VoidCallback onDetailTap;

  const _CollapsibleProductInfoCard({
    required this.product,
    required this.onDetailTap,
  });

  @override
  State<_CollapsibleProductInfoCard> createState() =>
      _CollapsibleProductInfoCardState();
}

class _CollapsibleProductInfoCardState
    extends State<_CollapsibleProductInfoCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final homeStrings = l10n.home;
    final evalStrings = l10n.evaluation;
    final p = widget.product;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.brandName.toUpperCase(),
                            style: context.text.labelSmall?.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.cleanName,
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.colors.onSurface,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.h12,
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: context.colors.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: !_isExpanded
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppDivider.dashed(indent: 0, endIndent: 0),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _SpecItem(
                                    label: homeStrings.specSpfLevel,
                                    value: p.spfLabel,
                                  ),
                                ),
                                AppSpacing.h12,
                                Expanded(
                                  child: _SpecItem(
                                    label: homeStrings.specPaGrade,
                                    value: p.paGrade,
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.v12,
                            Row(
                              children: [
                                Expanded(
                                  child: _SpecItem(
                                    label: homeStrings.specTexture,
                                    value: p.texture.isNotEmpty
                                        ? p.texture
                                        : '-',
                                  ),
                                ),
                                AppSpacing.h12,
                                Expanded(
                                  child: _SpecItem(
                                    label: homeStrings.specFinish,
                                    value:
                                        p.finish.isNotEmpty ? p.finish : '-',
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.v12,
                            const AppDivider.dashed(indent: 0, endIndent: 0),
                            AppSpacing.v12,
                            InkWell(
                              onTap: widget.onDetailTap,
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    evalStrings.viewProductDetailBtn,
                                    style: context.text.labelMedium?.copyWith(
                                      color: context.colors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  HugeIcon(
                                    icon: HugeIcons.strokeRoundedArrowRight01,
                                    size: 16,
                                    color: context.colors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  final String label;
  final String value;

  const _SpecItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: AppRadius.br12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.outline,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: context.text.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: context.colors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Kartu Skor Kecocokan bergaya fintech:
/// header label + status pill, angka skor besar tabular, dan bar segmen 6 kriteria.
class _FintechScoreCard extends StatelessWidget {
  final EvaluationResult result;
  final Color verdictColor;

  const _FintechScoreCard({
    required this.result,
    required this.verdictColor,
  });

  Color _segmentColor(EvaluationCriterionResult item) {
    if (item.isFullyMet) return AppColors.success;
    if (item.isPartiallyMet) return AppColors.accentOrange;
    return AppColors.accentRed;
  }

  @override
  Widget build(BuildContext context) {
    final evalStrings = context.l10n.evaluation;
    final verdictLabel = evalStrings.verdictLabel(result.verdict);
    final matchedCount = result.criteria.where((c) => c.isFullyMet).length;
    final totalCount = result.criteria.length;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris 1: Label metrik di kiri + Pill status berindikator titik di kanan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                evalStrings.matchScoreLabel,
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.outline,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: verdictColor.withValues(alpha: 0.12),
                  borderRadius: AppRadius.br24,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: verdictColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      verdictLabel,
                      style: context.text.labelSmall?.copyWith(
                        color: verdictColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.v12,

          // Baris 2: Angka skor besar bergaya saldo/KPI fintech
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${result.matchScore}',
                style: context.text.displayLarge?.copyWith(
                  fontSize: 44,
                  height: 1.0,
                  letterSpacing: -1.5,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 3),
              Text(
                '%',
                style: context.text.titleLarge?.copyWith(
                  color: context.colors.outline,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppSpacing.v16,

          // Baris 3: Segmented indicator bar 6 kriteria
          Row(
            children: [
              for (int i = 0; i < result.criteria.length; i++) ...[
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: _segmentColor(result.criteria[i]),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                if (i < result.criteria.length - 1) const SizedBox(width: 4),
              ],
            ],
          ),
          AppSpacing.v12,

          // Baris 4: Jumlah kriteria sesuai & rasio skor
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                evalStrings.criteriaMatchedCount(matchedCount, totalCount),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                '${result.matchScore} / 100',
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.outline,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CriteriaBreakdownCard extends StatelessWidget {
  final EvaluationResult result;
  const _CriteriaBreakdownCard({required this.result});

  dynamic _iconFor(EvaluationCriterionCode code) {
    return switch (code) {
      EvaluationCriterionCode.uvProtection => HugeIcons.strokeRoundedSun02,
      EvaluationCriterionCode.skinType => HugeIcons.strokeRoundedDroplet,
      EvaluationCriterionCode.activity => HugeIcons.strokeRoundedActivity01,
      EvaluationCriterionCode.skinConcern => HugeIcons.strokeRoundedAlert01,
      EvaluationCriterionCode.texture => HugeIcons.strokeRoundedSparkles,
      EvaluationCriterionCode.finish => HugeIcons.strokeRoundedCircle,
    };
  }

  Color _statusColor(EvaluationCriterionResult item) {
    if (item.isFullyMet) return AppColors.success;
    if (item.isPartiallyMet) return AppColors.accentOrange;
    return AppColors.accentRed;
  }

  String _formatEarned(double earned) {
    if (earned <= 0.05) return '+0%';
    if ((earned - earned.round()).abs() < 0.05) return '+${earned.round()}%';
    return '+${earned.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final evalStrings = context.l10n.evaluation;
    final criteria = result.criteria;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < criteria.length; i++) ...[
            _CriterionRow(
              icon: _iconFor(criteria[i].code),
              title: evalStrings.criterionTitle(criteria[i].code),
              statusText: evalStrings.criterionStatusLabel(criteria[i]),
              earnedText: _formatEarned(criteria[i].earnedPoints),
              statusColor: _statusColor(criteria[i]),
              comparisonLine:
                  evalStrings.criterionComparisonLine(criteria[i], result),
              explanationLine: criteria[i].isFullyMet
                  ? null
                  : evalStrings.criterionExplanation(criteria[i], result),
            ),
            if (i < criteria.length - 1)
              const AppDivider.dashed(indent: 0, endIndent: 0),
          ],
        ],
      ),
    );
  }
}

class _CriterionRow extends StatelessWidget {
  final dynamic icon;
  final String title;
  final String statusText;
  final String earnedText;
  final Color statusColor;
  final String comparisonLine;
  final String? explanationLine;

  const _CriterionRow({
    required this.icon,
    required this.title,
    required this.statusText,
    required this.earnedText,
    required this.statusColor,
    required this.comparisonLine,
    this.explanationLine,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: HugeIcon(icon: icon, color: statusColor, size: 18),
          ),
          AppSpacing.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                          height: 1.3,
                        ),
                      ),
                    ),
                    AppSpacing.h12,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          earnedText,
                          style: context.text.titleSmall?.copyWith(
                            color: context.colors.onSurface,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: statusColor,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              statusText,
                              style: context.text.labelSmall?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comparisonLine,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (explanationLine != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    explanationLine!,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.outline,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlternativeProductCard extends StatelessWidget {
  final EvaluationAlternative alternative;
  final Color verdictColor;
  final String verdictText;
  final VoidCallback onTap;

  const _AlternativeProductCard({
    required this.alternative,
    required this.verdictColor,
    required this.verdictText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = alternative.product;
    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 54,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHighest
                        .withValues(alpha: 0.4),
                    borderRadius: AppRadius.br12,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ProductAssetHelper.buildImage(
                    productCode: p.productCode,
                    productName: p.productName,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSecurityCheck,
                        color: verdictColor,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                AppSpacing.h12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.brandName.toUpperCase(),
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.outline,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p.cleanName,
                        style: context.text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${p.spfLabel} · ${p.paGrade} · $verdictText',
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.h8,
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: verdictColor.withValues(alpha: 0.12),
                    borderRadius: AppRadius.br16,
                  ),
                  child: Text(
                    '${alternative.score}%',
                    style: context.text.labelLarge?.copyWith(
                      color: verdictColor,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                AppSpacing.h4,
                HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  size: 16,
                  color: context.colors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
