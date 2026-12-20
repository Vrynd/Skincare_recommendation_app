import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_title.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/result_recommendation_helpers.dart';

class ResultRecommendationScreen extends StatefulWidget {
  final String sessionId;
  const ResultRecommendationScreen({super.key, required this.sessionId});

  @override
  State<ResultRecommendationScreen> createState() =>
      _ResultRecommendationScreenState();
}

class _ResultRecommendationScreenState
    extends State<ResultRecommendationScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RecommendationProvider>().loadSessionResults(
          widget.sessionId,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final offset = _scrollController.offset;
      if (offset <= 40.0) {
        setState(() {
          _scrollOffset = offset;
        });
      } else if (_scrollOffset < 40.0) {
        setState(() {
          _scrollOffset = 40.0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recStrings = l10n.recommendation;
    final provider = context.watch<RecommendationProvider>();
    final isRoutine = provider.isRoutineMode;
    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: recStrings.resultTitle,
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
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            if (provider.isLoading)
              AppEmptyState(
                icon: HugeIcons.strokeRoundedHourglass,
                title: recStrings.loadingResultTitle,
                description: recStrings.loadingResultDesc,
                height: 280,
              )
            else if (provider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedAlertCircle,
                      color: context.colors.error,
                      size: 48,
                    ),
                    AppSpacing.v16,
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge,
                    ),
                    AppSpacing.v24,
                    ElevatedButton(
                      onPressed: () => context
                          .read<RecommendationProvider>()
                          .loadSessionResults(widget.sessionId),
                      child: Text(l10n.common.retry),
                    ),
                  ],
                ),
              )
            else if (provider.currentSessionResults.isEmpty &&
                provider.routineResults.isEmpty &&
                provider.todayResults.isEmpty)
              AppEmptyState(
                icon: HugeIcons.strokeRoundedAlertCircle,
                title: recStrings.productsEmptyTitle,
                description: recStrings.productsEmptyDesc,
                height: 200,
              )
            else ...[
              _buildSummary(context, provider.currentSessionDetails),
              AppSpacing.v24,
              if (provider.activeModeResults.isEmpty &&
                  provider.currentSessionResults.isEmpty)
                AppEmptyState(
                  icon: HugeIcons.strokeRoundedAlertCircle,
                  title: recStrings.productsEmptyTitle,
                  description: recStrings.modeThresholdEmptyDesc,
                  height: 180,
                )
              else ...[
                AppTitleAction.none(title: recStrings.recommendedForYouTitle),
                AppSpacing.v12,
                ...(provider.activeModeResults.isNotEmpty
                        ? provider.activeModeResults.take(3).map((e) => e.toMap())
                        : provider.currentSessionResults.take(3))
                    .map((item) => productCard(item, isRoutine: isRoutine)),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, Map<String, dynamic>? details) {
    if (details == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final recStrings = l10n.recommendation;
    final provider = context.watch<RecommendationProvider>();
    final isRoutine = provider.isRoutineMode;

    final session = details['session'] as Map<String, dynamic>? ?? {};
    final concerns = List<String>.from(details['concerns'] as List? ?? []);

    final skinDisplay = SkinTypeModel.getDisplay(
      (session['skin_types'] ?? {})['skin_type_name'] as String?,
      isEn: l10n.isEnglish,
    );
    final concernDisplay = concerns.isEmpty
        ? recStrings.noneConcernName
        : concerns.length <= 1
            ? SkinConcernModel.getDisplay(
                concerns.first,
                isEn: l10n.isEnglish,
              )
            : '${SkinConcernModel.getDisplay(concerns.first, isEn: l10n.isEnglish)}, ${SkinConcernModel.getDisplay(concerns[1], isEn: l10n.isEnglish)}';

    final rawActivity = session['activity'] as String?;
    final activityDisplay = recStrings.activityFromCode(rawActivity?.toLowerCase());

    final rawTexture = session['texture_preference'] as String?;
    final textureDisplay = const {
      'gel': 'Gel',
      'cream': 'Cream',
      'lotion': 'Lotion',
      'serum': 'Serum',
      'milk': 'Milk',
      'watery': 'Watery',
      'stick': 'Stick',
      'spray': 'Spray',
      'mist': 'Mist',
    }[rawTexture?.toLowerCase()] ?? rawTexture ?? '-';

    final rawFinish = session['finish_preference'] as String?;
    final finishDisplay = const {
      'matte': 'Matte',
      'dewy': 'Dewy',
      'natural': 'Natural',
      'tone_up': 'Tone-Up',
    }[rawFinish?.toLowerCase()] ?? rawFinish ?? '-';

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      child: Column(
        children: isRoutine
            ? [
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedDroplet,
                  iconColor: AppColors.accentPurple,
                  title: recStrings.skinTypeLabel,
                  value: skinDisplay,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedAlert01,
                  iconColor: AppColors.accentOrange,
                  title: recStrings.skinConcernsLabel,
                  value: concernDisplay,
                  isEllipsis: concerns.length > 1,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedActivity01,
                  iconColor: AppColors.accentBlue,
                  title: recStrings.activityLabelTitle,
                  value: activityDisplay,
                  isEllipsis: true,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedSparkles,
                  iconColor: AppColors.accentTeal,
                  title: recStrings.textureLabel,
                  value: textureDisplay,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedCircle,
                  iconColor: AppColors.accentPink,
                  title: recStrings.finishLabel,
                  value: finishDisplay,
                  showDivider: false,
                ),
              ]
            : [
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedActivity01,
                  iconColor: AppColors.accentBlue,
                  title: recStrings.todayActivityLabelTitle,
                  value: activityDisplay,
                  isEllipsis: true,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedDroplet,
                  iconColor: AppColors.accentPurple,
                  title: recStrings.skinTypeLabel,
                  value: skinDisplay,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedAlert01,
                  iconColor: AppColors.accentOrange,
                  title: recStrings.skinConcernsLabel,
                  value: concernDisplay,
                  isEllipsis: concerns.length > 1,
                ),
                summaryItemTile(
                  icon: HugeIcons.strokeRoundedCircle,
                  iconColor: AppColors.accentPink,
                  title: recStrings.finishLabel,
                  value: finishDisplay,
                  showDivider: false,
                ),
              ],
      ),
    );
  }
}
