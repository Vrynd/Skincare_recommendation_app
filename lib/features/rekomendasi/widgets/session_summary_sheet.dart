import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/services/recommendation_service.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/result_recommendation_helpers.dart';

class SessionSummarySheet extends StatefulWidget {
  final String sessionId;

  const SessionSummarySheet({
    super.key,
    required this.sessionId,
  });

  static Future<void> show({
    required BuildContext context,
    required String sessionId,
  }) {
    return AppBottomSheet.show(
      context: context,
      child: SessionSummarySheet(
        sessionId: sessionId,
      ),
    );
  }

  @override
  State<SessionSummarySheet> createState() => _SessionSummarySheetState();
}

class _SessionSummarySheetState extends State<SessionSummarySheet> {
  bool _isLoading = true;
  Map<String, dynamic>? _details;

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
      final details = await service.fetchSessionDetails(widget.sessionId);
      if (mounted) {
        setState(() {
          _details = details;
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 250,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final l10n = context.l10n;
    final recStrings = l10n.recommendation;

    if (_details == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(
            recStrings.summaryErrorTitle,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            recStrings.summaryErrorDesc,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    final session = _details!['session'] as Map<String, dynamic>? ?? {};
    final concerns = List<String>.from(_details!['concerns'] as List? ?? []);
    final ingredients = List<String>.from(
      _details!['ingredients'] as List? ?? [],
    );

    final skinDisplay = SkinTypeModel.getDisplay(
      (session['skin_types'] ?? {})['skin_type_name'] as String?,
      isEn: l10n.isEnglish,
    );

    final concernDisplay = concerns.isEmpty
        ? '-'
        : concerns.length <= 1
            ? SkinConcernModel.getDisplay(
                concerns.first,
                isEn: l10n.isEnglish,
              )
            : '${SkinConcernModel.getDisplay(concerns.first, isEn: l10n.isEnglish)}, ...';

    final rawFinish = session['finish_preference'] as String?;
    final finishDisplay = const {
      'matte': 'Matte',
      'dewy': 'Dewy / Glowy',
      'natural': 'Natural / Satin',
      'tone_up': 'Tone-Up',
    }[rawFinish?.toLowerCase()] ?? rawFinish ?? '-';

    final uvStr = uvDisplay(
      session['uv_index'],
      session['uv_risk_level'] as String?,
      isEn: l10n.isEnglish,
    );
    final loc = session['location_name'] as String?;
    final locDisplay = loc != null && loc.isNotEmpty ? loc : '-';
    final allergyStr = allergyDisplay(
      session['allergy_status'] as String?,
      isEn: l10n.isEnglish,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          recStrings.summaryTitle,
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colors.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        AppSpacing.v4,
        Text(
          recStrings.summarySubtitle,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurface.withValues(alpha: 0.6),
          ),
          textAlign: TextAlign.center,
        ),
        AppSpacing.v20,
        AppContainer.bordered(
          borderRadius: AppRadius.br24,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              summaryTile(0, skinDisplay, isEn: l10n.isEnglish),
              summaryTile(1, concernDisplay, isEn: l10n.isEnglish),
              summaryTile(2, finishDisplay, isEn: l10n.isEnglish),
              summaryTile(3, uvStr, isEn: l10n.isEnglish),
              summaryTile(4, locDisplay, isEn: l10n.isEnglish),
              summaryTile(5, allergyStr, isEn: l10n.isEnglish),
            ],
          ),
        ),
        if (ingredients.isNotEmpty) ...[
          AppSpacing.v12,
          AppContainer.bordered(
            borderRadius: AppRadius.br24,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recStrings.avoidedIngredientsTitle,
                  style: context.text.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AppSpacing.v12,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ingredients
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
