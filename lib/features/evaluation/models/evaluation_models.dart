import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';

/// Kategori hasil evaluasi kecocokan produk sunscreen pengguna.
enum EvaluationVerdict {
  highlySuitable,
  suitable,
  fairlySuitable,
  reconsider;

  static EvaluationVerdict fromScore(int score) {
    if (score >= 80) return EvaluationVerdict.highlySuitable;
    if (score >= 60) return EvaluationVerdict.suitable;
    if (score >= 40) return EvaluationVerdict.fairlySuitable;
    return EvaluationVerdict.reconsider;
  }
}

/// Enam kriteria evaluasi kecocokan produk sunscreen (total bobot 100%).
enum EvaluationCriterionCode {
  uvProtection,
  skinType,
  activity,
  skinConcern,
  texture,
  finish,
}

/// Data produk sunscreen beserta klaim bertingkat untuk evaluasi kecocokan.
class EvaluationProduct {
  final String productId;
  final String? productCode;
  final String brandName;
  final String productName;
  final String bpomNumber;
  final int spf;
  final bool spfIsPlus;
  final String paGrade;
  final bool paIsAssumed;
  final String? sunscreenType;
  final String texture;
  final String finish;
  final bool isWaterResistant;
  final bool isVeryWaterResistant;
  final bool isNonComedogenic;
  final bool isOilFree;
  final Map<String, double> skinTypeLevels;
  final Map<String, double> skinConcernStrengths;
  final List<Map<String, String>> ingredients;

  const EvaluationProduct({
    required this.productId,
    this.productCode,
    required this.brandName,
    required this.productName,
    required this.bpomNumber,
    required this.spf,
    this.spfIsPlus = false,
    required this.paGrade,
    this.paIsAssumed = false,
    this.sunscreenType,
    required this.texture,
    required this.finish,
    this.isWaterResistant = false,
    this.isVeryWaterResistant = false,
    this.isNonComedogenic = false,
    this.isOilFree = false,
    this.skinTypeLevels = const {},
    this.skinConcernStrengths = const {},
    this.ingredients = const [],
  });

  String get spfLabel => 'SPF $spf${spfIsPlus ? '+' : ''}';

  String get cleanName {
    final regex = RegExp(
      r'\s*(?:SPF\s*\d+\+?|\bPA\+{1,4}\b).*$',
      caseSensitive: false,
    );
    final cleaned = productName.replaceAll(regex, '').trim();
    return cleaned.isNotEmpty ? cleaned : productName;
  }

  factory EvaluationProduct.fromSupabase(Map<String, dynamic> json) {
    final skinTypeLevels = <String, double>{};
    final rawSkinTypes = json['product_skin_types'];
    if (rawSkinTypes is List) {
      for (final row in rawSkinTypes) {
        if (row is Map && row['skin_types'] is Map) {
          final st = row['skin_types'] as Map;
          final rawCode =
              (st['skin_type_code'] ?? st['skin_type_name'] ?? '').toString();
          final normalized = normalizeSkinCode(rawCode);
          if (normalized.isNotEmpty) {
            final level = (row['suitability_level'] as num?)?.toDouble() ?? 1.0;
            skinTypeLevels[normalized] = level;
          }
        }
      }
    }

    final concernStrengths = <String, double>{};
    final rawConcerns = json['product_skin_concerns'];
    if (rawConcerns is List) {
      for (final row in rawConcerns) {
        if (row is Map && row['skin_concerns'] is Map) {
          final sc = row['skin_concerns'] as Map;
          final rawCode =
              (sc['skin_concern_code'] ?? sc['skin_concern_name'] ?? '')
                  .toString();
          final normalized = normalizeConcernCode(rawCode);
          if (normalized.isNotEmpty) {
            final strength = (row['claim_strength'] as num?)?.toDouble() ?? 1.0;
            concernStrengths[normalized] = strength;
          }
        }
      }
    }

    final ingredients = <Map<String, String>>[];
    final seen = <String>{};
    final rawIngredients = json['product_ingredients'];
    if (rawIngredients is List) {
      for (final row in rawIngredients) {
        if (row is Map && row['ingredients'] is Map) {
          final ing = row['ingredients'] as Map;
          final code = (ing['ingredient_code'] ?? '').toString().trim();
          final name = (ing['ingredient_name'] ?? code).toString().trim();
          final category = (ing['category'] ?? '').toString().trim();
          final key = code.isNotEmpty ? code : name;
          if (name.isNotEmpty && seen.add(key)) {
            ingredients.add({
              'code': code,
              'name': name,
              'category': category,
            });
          }
        }
      }
    }

    return EvaluationProduct(
      productId: (json['product_id'] ?? '').toString(),
      productCode: json['product_code']?.toString(),
      brandName: (json['brand_name'] ?? '-').toString(),
      productName: (json['product_name'] ?? '-').toString(),
      bpomNumber: (json['bpom_number'] ?? '-').toString(),
      spf: (json['spf'] as num?)?.toInt() ?? 30,
      spfIsPlus: json['spf_is_plus'] as bool? ?? false,
      paGrade: (json['pa_grade'] ?? 'PA+++').toString(),
      paIsAssumed: json['pa_is_assumed'] as bool? ?? false,
      sunscreenType: json['sunscreen_type']?.toString(),
      texture: (json['texture'] ?? '').toString(),
      finish: (json['finish'] ?? '').toString(),
      isWaterResistant: json['is_water_resistant'] as bool? ?? false,
      isVeryWaterResistant: json['is_very_water_resistant'] as bool? ?? false,
      isNonComedogenic: json['is_non_comedogenic'] as bool? ?? false,
      isOilFree: json['is_oil_free'] as bool? ?? false,
      skinTypeLevels: skinTypeLevels,
      skinConcernStrengths: concernStrengths,
      ingredients: ingredients,
    );
  }

  /// Konversi ke map yang kompatibel dengan `ProductDetailScreen` & `HomeRecommendationCard`.
  Map<String, dynamic> toProductDetailMap() {
    return {
      'product_id': productId,
      'product_code': productCode,
      'brand_name': brandName,
      'product_name': productName,
      'bpom_number': bpomNumber,
      'spf': spf,
      'spf_is_plus': spfIsPlus,
      'pa_grade': paGrade,
      'pa_is_assumed': paIsAssumed,
      'sunscreen_type': sunscreenType,
      'texture': texture,
      'finish': finish,
      'is_water_resistant': isWaterResistant,
      'is_very_water_resistant': isVeryWaterResistant,
      'is_non_comedogenic': isNonComedogenic,
      'is_oil_free': isOilFree,
      'skin_types': skinTypeLevels.keys.toList(),
      'skin_concerns': skinConcernStrengths.keys.toList(),
      'ingredients': ingredients,
      'category': 'sunscreen',
      'spf_value': spf.toString(),
    };
  }

  static String normalizeSkinCode(String raw) {
    final lower = raw.trim().toLowerCase();
    return switch (lower) {
      'st001' || 'oily' || 'berminyak' => 'oily',
      'st002' || 'dry' || 'kering' => 'dry',
      'st003' || 'combination' || 'kombinasi' => 'combination',
      'st004' || 'normal' => 'normal',
      'st005' || 'sensitive' || 'sensitif' => 'sensitive',
      _ => lower,
    };
  }

  static String normalizeConcernCode(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'sc001' || lower == 'acne' || lower == 'jerawat') {
      return 'acne';
    }
    if (lower == 'sc002' ||
        lower == 'hyperpigmentation' ||
        lower.contains('hiperpigmentasi') ||
        lower.contains('kusam')) {
      return 'hyperpigmentation';
    }
    if (lower == 'sc003' ||
        lower == 'sensitive_irritation' ||
        lower.contains('irritation') ||
        lower.contains('sensitif') ||
        lower.contains('iritasi')) {
      return 'sensitive_irritation';
    }
    if (lower == 'sc004' || lower == 'aging' || lower.contains('penuaan')) {
      return 'aging';
    }
    return lower;
  }
}

/// Rincian evaluasi untuk satu kriteria penilaian.
class EvaluationCriterionResult {
  final EvaluationCriterionCode code;
  final int weightPercent;
  final double degree;
  final double earnedPoints;
  final double maxPoints;

  const EvaluationCriterionResult({
    required this.code,
    required this.weightPercent,
    required this.degree,
    required this.earnedPoints,
    required this.maxPoints,
  });

  bool get isFullyMet => degree >= 0.99;
  bool get isPartiallyMet => degree > 0.0 && degree < 0.99;
  bool get isUnmet => degree <= 0.0;
}

/// Ringkasan alternatif produk yang lebih cocok jika produk evaluasi kurang optimal.
class EvaluationAlternative {
  final EvaluationProduct product;
  final int score;
  final EvaluationVerdict verdict;

  const EvaluationAlternative({
    required this.product,
    required this.score,
    required this.verdict,
  });
}

/// Parameter masukan lengkap untuk melakukan evaluasi kecocokan produk.
class EvaluationInput {
  final EvaluationProduct product;
  final SkinTypeModel skinType;
  final List<SkinConcernModel> skinConcerns;
  final String activityCode;
  final String texturePreferenceCode;
  final String finishPreferenceCode;
  final String locationName;
  final double uvIndex;
  final String uvRiskLevel;
  final String usageTimeCode;
  final bool isForecastUv;

  const EvaluationInput({
    required this.product,
    required this.skinType,
    required this.skinConcerns,
    required this.activityCode,
    required this.texturePreferenceCode,
    required this.finishPreferenceCode,
    required this.locationName,
    required this.uvIndex,
    required this.uvRiskLevel,
    required this.usageTimeCode,
    required this.isForecastUv,
  });
}

/// Hasil evaluasi kecocokan lengkap untuk satu produk sunscreen milik pengguna.
class EvaluationResult {
  final EvaluationProduct product;
  final EvaluationInput input;
  final int matchScore;
  final EvaluationVerdict verdict;
  final int targetSpf;
  final String targetPa;
  final List<EvaluationCriterionResult> criteria;
  final List<String> avoidIngredientAlerts;
  final List<EvaluationAlternative> alternatives;

  const EvaluationResult({
    required this.product,
    required this.input,
    required this.matchScore,
    required this.verdict,
    required this.targetSpf,
    required this.targetPa,
    required this.criteria,
    required this.avoidIngredientAlerts,
    required this.alternatives,
  });

  EvaluationCriterionResult criterionFor(EvaluationCriterionCode code) {
    return criteria.firstWhere((c) => c.code == code);
  }

  List<EvaluationCriterionResult> get unmetOrPartialCriteria =>
      criteria.where((c) => !c.isFullyMet).toList();
}
