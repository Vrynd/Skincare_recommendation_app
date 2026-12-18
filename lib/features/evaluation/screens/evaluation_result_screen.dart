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
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/provider/evaluation_provider.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';

/// Halaman hasil Evaluasi Kecocokan Produk Sunscreen pengguna.
/// Menampilkan kategori kecocokan, rincian 6 kriteria, catatan pemakaian,
/// alternatif yang lebih sesuai, dan disclaimer non-medis.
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                children: [
                  _VerdictHeroCard(
                    result: result,
                    verdictColor: _verdictColor(result.verdict),
                  ),
                  AppSpacing.v20,

                  _SectionLabel(evalStrings.evaluatedContextHeader),
                  AppSpacing.v8,
                  _ContextSummaryCard(result: result),
                  AppSpacing.v20,

                  _SectionLabel(evalStrings.criteriaBreakdownHeader),
                  AppSpacing.v8,
                  _CriteriaBreakdownCard(result: result),
                  AppSpacing.v20,

                  _SectionLabel(evalStrings.guidanceHeader),
                  AppSpacing.v8,
                  _GuidanceNotesCard(
                    tips: evalStrings.buildGuidanceTips(result),
                  ),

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

                  AppSpacing.v16,
                  _DisclaimerCard(
                    title: evalStrings.disclaimerTitle,
                    body: evalStrings.disclaimerBody,
                  ),
                  AppSpacing.v24,

                  Row(
                    children: [
                      Expanded(
                        child: AppButton.outline(
                          title: evalStrings.viewProductDetailBtn,
                          height: 50,
                          borderRadius: AppRadius.br24,
                          onTap: () => context.push(
                            '${AppRouter.productDetailPath}/${result.product.productId}',
                            extra: result.product.toProductDetailMap(),
                          ),
                        ),
                      ),
                      AppSpacing.h12,
                      Expanded(
                        child: AppButton.primary(
                          title: evalStrings.reEvaluateBtn,
                          height: 50,
                          borderRadius: AppRadius.br24,
                          onTap: _handleBack,
                        ),
                      ),
                    ],
                  ),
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

class _VerdictHeroCard extends StatelessWidget {
  final EvaluationResult result;
  final Color verdictColor;

  const _VerdictHeroCard({
    required this.result,
    required this.verdictColor,
  });

  @override
  Widget build(BuildContext context) {
    final evalStrings = context.l10n.evaluation;
    final p = result.product;
    final verdictLabel = evalStrings.verdictLabel(result.verdict);
    final summaryLine = evalStrings.verdictHeadlineSummary(result);

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      borderColor: verdictColor.withValues(alpha: 0.3),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 74,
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
                        size: 24,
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
                        p.brandName.toUpperCase(),
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.9,
                        ),
                      ),
                      AppSpacing.v4,
                      Text(
                        p.cleanName,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.onSurface,
                          height: 1.25,
                        ),
                      ),
                      AppSpacing.v8,
                      Text(
                        '${p.spfLabel} · ${p.paGrade}'
                        '${p.texture.isNotEmpty ? ' · ${p.texture}' : ''}'
                        '${p.finish.isNotEmpty ? ' · ${p.finish}' : ''}',
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const AppDivider.dashed(indent: 0, endIndent: 0),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      evalStrings.matchScoreLabel,
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.outline,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${result.matchScore}%',
                      style: context.text.displayMedium?.copyWith(
                        color: verdictColor,
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                AppSpacing.h20,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: verdictColor.withValues(alpha: 0.12),
                          borderRadius: AppRadius.br24,
                        ),
                        child: Text(
                          verdictLabel,
                          style: context.text.labelMedium?.copyWith(
                            color: verdictColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      AppSpacing.v8,
                      Text(
                        summaryLine,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          height: 1.45,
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

class _ContextSummaryCard extends StatelessWidget {
  final EvaluationResult result;
  const _ContextSummaryCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recStrings = l10n.recommendation;
    final input = result.input;

    final activeConcerns =
        input.skinConcerns.where((c) => c.skinConcernId != 'none').toList();
    final concernText = activeConcerns.isEmpty
        ? recStrings.noneConcernName
        : activeConcerns
            .map((c) => SkinConcernModel.getDisplay(
                  c.skinConcernName,
                  isEn: l10n.isEnglish,
                ))
            .join(', ');

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppTile.modern(
            icon: HugeIcons.strokeRoundedSun02,
            iconColor: AppColors.accentAmber,
            title: recStrings.uvIndexLabel,
            value:
                '${input.locationName} · UV ${input.uvIndex.toStringAsFixed(1)}',
            padding: const EdgeInsets.symmetric(horizontal: 16),
            showDivider: true,
          ),
          AppTile.modern(
            icon: HugeIcons.strokeRoundedDroplet,
            iconColor: AppColors.accentPurple,
            title: recStrings.skinTypeLabel,
            value: input.skinType.localizedName(isEn: l10n.isEnglish),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            showDivider: true,
          ),
          AppTile.modern(
            icon: HugeIcons.strokeRoundedAlert01,
            iconColor: AppColors.accentOrange,
            title: recStrings.skinConcernsLabel,
            value: concernText,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            showDivider: true,
          ),
          AppTile.modern(
            icon: HugeIcons.strokeRoundedActivity01,
            iconColor: AppColors.accentBlue,
            title: recStrings.activityLabelTitle,
            value: recStrings.activityFromCode(input.activityCode),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            showDivider: false,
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
              weightText: '${criteria[i].weightPercent}%',
              statusText: evalStrings.criterionStatusLabel(criteria[i]),
              earnedText: _formatEarned(criteria[i].earnedPoints),
              statusColor: _statusColor(criteria[i]),
              degree: criteria[i].degree,
              comparisonLine:
                  evalStrings.criterionComparisonLine(criteria[i], result),
              explanationLine:
                  evalStrings.criterionExplanation(criteria[i], result),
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
  final String weightText;
  final String statusText;
  final String earnedText;
  final Color statusColor;
  final double degree;
  final String comparisonLine;
  final String explanationLine;

  const _CriterionRow({
    required this.icon,
    required this.title,
    required this.weightText,
    required this.statusText,
    required this.earnedText,
    required this.statusColor,
    required this.degree,
    required this.comparisonLine,
    required this.explanationLine,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HugeIcon(icon: icon, color: statusColor, size: 18),
              AppSpacing.h8,
              Expanded(
                child: Text(
                  '$title ($weightText)',
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: AppRadius.br16,
                ),
                child: Text(
                  statusText,
                  style: context.text.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              AppSpacing.h8,
              Text(
                earnedText,
                style: context.text.labelLarge?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          AppSpacing.v8,
          ClipRRect(
            borderRadius: AppRadius.br8,
            child: LinearProgressIndicator(
              value: degree.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: context.colors.outline.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          AppSpacing.v8,
          Text(
            comparisonLine,
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            explanationLine,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.outline,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidanceNotesCard extends StatelessWidget {
  final List<String> tips;
  const _GuidanceNotesCard({required this.tips});

  @override
  Widget build(BuildContext context) {
    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < tips.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.primary,
                    ),
                  ),
                ),
                AppSpacing.h12,
                Expanded(
                  child: Text(
                    tips[i],
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            if (i < tips.length - 1) AppSpacing.v12,
          ],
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

class _DisclaimerCard extends StatelessWidget {
  final String title;
  final String body;

  const _DisclaimerCard({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainer.bordered(
      borderRadius: AppRadius.br16,
      color: context.colors.surfaceContainerHighest.withValues(alpha: 0.35),
      borderColor: context.colors.outline.withValues(alpha: 0.15),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedInformationCircle,
              color: context.colors.outline,
              size: 18,
            ),
          ),
          AppSpacing.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.text.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colors.onSurface,
                  ),
                ),
                AppSpacing.v4,
                Text(
                  body,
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
    );
  }
}
