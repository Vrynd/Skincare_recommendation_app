import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';

/// Mesin evaluasi kecocokan produk sunscreen berbasis aturan (6 kriteria penuh, bobot 100%).
/// Selaras dengan metodologi Rule-Based Scoring pada backend `scoring.ts`.
class EvaluationScoringEngine {
  static const double weightUv = 0.25;
  static const double weightSkinType = 0.25;
  static const double weightActivity = 0.20;
  static const double weightSkinConcern = 0.10;
  static const double weightTexture = 0.10;
  static const double weightFinish = 0.10;

  static const List<List<String>> _textureGroups = [
    ['gel', 'serum', 'watery'],
    ['cream', 'lotion', 'milk'],
    ['spray', 'mist'],
    ['stick'],
  ];

  static const Map<String, List<String>> _finishNeighbors = {
    'matte': ['natural'],
    'natural': ['matte', 'dewy'],
    'dewy': ['natural'],
    'tone_up': [],
  };

  /// Menentukan kebutuhan minimum SPF & PA berdasarkan Indeks UV lingkungan.
  static ({int spf, String pa}) getUvTarget(double uvIndex) {
    if (uvIndex < 6.0) {
      return (spf: 30, pa: 'PA+++');
    } else if (uvIndex < 8.0) {
      return (spf: 50, pa: 'PA+++');
    }
    return (spf: 50, pa: 'PA++++');
  }

  static int paToNumber(String pa) {
    final normalized = pa.toUpperCase().replaceAll(RegExp(r'\s+'), '');
    if (normalized.contains('PA++++')) return 4;
    if (normalized.contains('PA+++')) return 3;
    if (normalized.contains('PA++')) return 2;
    if (normalized.contains('PA+')) return 1;
    return 0;
  }

  static bool comparePaGrade(String productPa, String minimumPa) {
    return paToNumber(productPa) >= paToNumber(minimumPa);
  }

  /// C1: Derajat kecocokan proteksi UV (SPF & PA terhadap target UV lingkungan).
  static double calculateUvProtectionScore({
    required int productSpf,
    required String productPa,
    required int targetSpf,
    required String targetPa,
    bool paIsAssumed = false,
  }) {
    final isSpfMet = productSpf >= targetSpf;
    final isPaMet = comparePaGrade(productPa, targetPa);
    final spfCredit = isSpfMet ? 0.5 : 0.0;
    final paCredit = isPaMet ? (paIsAssumed ? 0.25 : 0.5) : 0.0;
    return spfCredit + paCredit;
  }

  /// C2: Derajat kecocokan jenis kulit.
  static double calculateSkinTypeScore({
    required String userSkinCode,
    required Map<String, double> productSkinLevels,
  }) {
    final normalized = EvaluationProduct.normalizeSkinCode(userSkinCode);
    final ownLevel = productSkinLevels[normalized];
    if (ownLevel != null) return ownLevel.clamp(0.0, 1.0);

    final neutralLevel =
        productSkinLevels['normal'] ?? productSkinLevels['all_skin_types'];
    if (neutralLevel != null || normalized == 'normal') {
      final base = neutralLevel ?? 0.6;
      return base < 0.6 ? base.clamp(0.0, 1.0) : 0.6;
    }
    return 0.0;
  }

  /// C3: Derajat kecocokan aktivitas terhadap ketahanan air produk.
  static double calculateActivityScore({
    required String activityCode,
    required bool isWaterResistant,
    required bool isVeryWaterResistant,
  }) {
    final hasWaterResistance = isWaterResistant || isVeryWaterResistant;
    switch (activityCode) {
      case 'indoor':
        return 1.0;
      case 'outdoor_light':
        return hasWaterResistance ? 1.0 : 0.5;
      case 'outdoor_intense':
      case 'sport':
        return hasWaterResistance ? 1.0 : 0.0;
      case 'swim':
        if (isVeryWaterResistant) return 1.0;
        if (isWaterResistant) return 0.5;
        return 0.0;
      default:
        return 0.0;
    }
  }

  /// C4: Derajat kecocokan masalah kulit (rata-rata claim_strength 0..1).
  static double calculateSkinConcernScore({
    required List<String> userConcernCodes,
    required Map<String, double> productConcernStrengths,
  }) {
    final active = userConcernCodes
        .map(EvaluationProduct.normalizeConcernCode)
        .where((c) => c.isNotEmpty && c != 'none')
        .toList();
    if (active.isEmpty) return 1.0;

    var total = 0.0;
    for (final code in active) {
      total += productConcernStrengths[code] ?? 0.0;
    }
    return ((total / active.length) * 100).roundToDouble() / 100;
  }

  /// C5: Derajat kecocokan tekstur produk.
  static double calculateTextureScore({
    required String? texturePreference,
    required String productTexture,
  }) {
    if (texturePreference == null || texturePreference.isEmpty) return 1.0;
    final pTex = productTexture.trim().toLowerCase();
    final uTex = texturePreference.trim().toLowerCase();
    if (pTex == uTex) return 1.0;

    for (final group in _textureGroups) {
      if (group.contains(uTex) && group.contains(pTex)) {
        return 0.5;
      }
    }
    return 0.0;
  }

  /// C6: Derajat kecocokan hasil akhir (finish) produk.
  static double calculateFinishScore({
    required String? finishPreference,
    required String productFinish,
  }) {
    if (finishPreference == null || finishPreference.isEmpty) return 1.0;
    final pFinish = productFinish.trim().toLowerCase();
    final uFinish = finishPreference.trim().toLowerCase();
    if (pFinish == uFinish) return 1.0;

    final neighbors = _finishNeighbors[uFinish] ?? const [];
    if (neighbors.contains(pFinish)) return 0.5;
    return 0.0;
  }

  /// Mengevaluasi 1 produk target sekaligus mencari alternatif lebih cocok bila ada.
  static EvaluationResult evaluate({
    required EvaluationInput input,
    List<EvaluationProduct> catalog = const [],
  }) {
    final target = getUvTarget(input.uvIndex);
    final userSkinCode = EvaluationProduct.normalizeSkinCode(
      input.skinType.skinTypeCode.isNotEmpty
          ? input.skinType.skinTypeCode
          : input.skinType.skinTypeName,
    );
    final concernCodes = input.skinConcerns
        .where((c) => c.skinConcernId != 'none')
        .map((c) => c.skinConcernCode.isNotEmpty
            ? c.skinConcernCode
            : c.skinConcernName)
        .toList();

    final scored = _scoreSingle(
      product: input.product,
      userSkinCode: userSkinCode,
      concernCodes: concernCodes,
      activityCode: input.activityCode,
      texturePref: input.texturePreferenceCode,
      finishPref: input.finishPreferenceCode,
      targetSpf: target.spf,
      targetPa: target.pa,
    );

    final avoidAlerts = input.product.ingredients
        .where((ing) => (ing['category'] ?? '').toLowerCase() == 'avoid')
        .map((ing) => ing['name'] ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    final alternatives = <EvaluationAlternative>[];
    if (catalog.isNotEmpty && scored.score < 80) {
      final candidates = <EvaluationAlternative>[];
      for (final item in catalog) {
        if (item.productId == input.product.productId) continue;
        final itemEval = _scoreSingle(
          product: item,
          userSkinCode: userSkinCode,
          concernCodes: concernCodes,
          activityCode: input.activityCode,
          texturePref: input.texturePreferenceCode,
          finishPref: input.finishPreferenceCode,
          targetSpf: target.spf,
          targetPa: target.pa,
        );
        if (itemEval.score > scored.score) {
          candidates.add(
            EvaluationAlternative(
              product: item,
              score: itemEval.score,
              verdict: EvaluationVerdict.fromScore(itemEval.score),
            ),
          );
        }
      }
      candidates.sort(
        (a, b) =>
            b.score.compareTo(a.score) != 0
                ? b.score.compareTo(a.score)
                : a.product.productName.compareTo(b.product.productName),
      );
      alternatives.addAll(candidates.take(2));
    }

    return EvaluationResult(
      product: input.product,
      input: input,
      matchScore: scored.score,
      verdict: EvaluationVerdict.fromScore(scored.score),
      targetSpf: target.spf,
      targetPa: target.pa,
      criteria: scored.criteria,
      avoidIngredientAlerts: avoidAlerts,
      alternatives: alternatives,
    );
  }

  static ({int score, List<EvaluationCriterionResult> criteria}) _scoreSingle({
    required EvaluationProduct product,
    required String userSkinCode,
    required List<String> concernCodes,
    required String activityCode,
    required String texturePref,
    required String finishPref,
    required int targetSpf,
    required String targetPa,
  }) {
    final sUv = calculateUvProtectionScore(
      productSpf: product.spf,
      productPa: product.paGrade,
      targetSpf: targetSpf,
      targetPa: targetPa,
      paIsAssumed: product.paIsAssumed,
    );
    final sSkin = calculateSkinTypeScore(
      userSkinCode: userSkinCode,
      productSkinLevels: product.skinTypeLevels,
    );
    final sActivity = calculateActivityScore(
      activityCode: activityCode,
      isWaterResistant: product.isWaterResistant,
      isVeryWaterResistant: product.isVeryWaterResistant,
    );
    final sConcern = calculateSkinConcernScore(
      userConcernCodes: concernCodes,
      productConcernStrengths: product.skinConcernStrengths,
    );
    final sTexture = calculateTextureScore(
      texturePreference: texturePref,
      productTexture: product.texture,
    );
    final sFinish = calculateFinishScore(
      finishPreference: finishPref,
      productFinish: product.finish,
    );

    final rawSum = weightUv * sUv +
        weightSkinType * sSkin +
        weightActivity * sActivity +
        weightSkinConcern * sConcern +
        weightTexture * sTexture +
        weightFinish * sFinish;

    final finalScore = (rawSum * 100).round().clamp(0, 100);

    final criteria = [
      EvaluationCriterionResult(
        code: EvaluationCriterionCode.uvProtection,
        weightPercent: 25,
        degree: sUv,
        earnedPoints: sUv * 25.0,
        maxPoints: 25.0,
      ),
      EvaluationCriterionResult(
        code: EvaluationCriterionCode.skinType,
        weightPercent: 25,
        degree: sSkin,
        earnedPoints: sSkin * 25.0,
        maxPoints: 25.0,
      ),
      EvaluationCriterionResult(
        code: EvaluationCriterionCode.activity,
        weightPercent: 20,
        degree: sActivity,
        earnedPoints: sActivity * 20.0,
        maxPoints: 20.0,
      ),
      EvaluationCriterionResult(
        code: EvaluationCriterionCode.skinConcern,
        weightPercent: 10,
        degree: sConcern,
        earnedPoints: sConcern * 10.0,
        maxPoints: 10.0,
      ),
      EvaluationCriterionResult(
        code: EvaluationCriterionCode.texture,
        weightPercent: 10,
        degree: sTexture,
        earnedPoints: sTexture * 10.0,
        maxPoints: 10.0,
      ),
      EvaluationCriterionResult(
        code: EvaluationCriterionCode.finish,
        weightPercent: 10,
        degree: sFinish,
        earnedPoints: sFinish * 10.0,
        maxPoints: 10.0,
      ),
    ];

    return (score: finalScore, criteria: criteria);
  }
}
