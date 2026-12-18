import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/services/evaluation_scoring_engine.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';

void main() {
  const oilySkin = SkinTypeModel(
    skinTypeId: 'st-oily',
    skinTypeCode: 'oily',
    skinTypeName: 'Berminyak',
    description: '',
  );

  const acneConcern = SkinConcernModel(
    skinConcernId: 'sc-acne',
    skinConcernCode: 'acne',
    skinConcernName: 'Jerawat',
    description: '',
  );

  const noneConcern = SkinConcernModel(
    skinConcernId: 'none',
    skinConcernCode: 'none',
    skinConcernName: 'Tidak Ada',
    description: '',
  );

  group('EvaluationScoringEngine', () {
    test('returns 100 and highlySuitable when all 6 criteria match', () {
      const product = EvaluationProduct(
        productId: 'p1',
        brandName: 'Brand A',
        productName: 'Ultra Gel SPF 50+ PA++++',
        bpomNumber: 'NA18240100001',
        spf: 50,
        spfIsPlus: true,
        paGrade: 'PA++++',
        texture: 'Gel',
        finish: 'Matte',
        isWaterResistant: true,
        skinTypeLevels: {'oily': 1.0},
        skinConcernStrengths: {'acne': 1.0},
      );

      final result = EvaluationScoringEngine.evaluate(
        input: const EvaluationInput(
          product: product,
          skinType: oilySkin,
          skinConcerns: [acneConcern],
          activityCode: 'outdoor_light',
          texturePreferenceCode: 'gel',
          finishPreferenceCode: 'matte',
          locationName: 'Jakarta',
          uvIndex: 8.5,
          uvRiskLevel: 'very_high',
          usageTimeCode: 'realtime',
          isForecastUv: false,
        ),
      );

      expect(result.matchScore, 100);
      expect(result.verdict, EvaluationVerdict.highlySuitable);
      expect(result.targetSpf, 50);
      expect(result.targetPa, 'PA++++');
      expect(result.unmetOrPartialCriteria, isEmpty);
    });

    test('returns reconsider when product mismatches UV, skin, activity, texture, and finish', () {
      const weakProduct = EvaluationProduct(
        productId: 'p2',
        brandName: 'Brand B',
        productName: 'Light Cream SPF 15 PA++',
        bpomNumber: 'NA18240100002',
        spf: 15,
        paGrade: 'PA++',
        texture: 'Cream',
        finish: 'Dewy',
        isWaterResistant: false,
        skinTypeLevels: {'dry': 1.0},
        skinConcernStrengths: {},
      );

      const betterProduct = EvaluationProduct(
        productId: 'p3',
        brandName: 'Brand C',
        productName: 'Sport Gel SPF 50 PA++++',
        bpomNumber: 'NA18240100003',
        spf: 50,
        paGrade: 'PA++++',
        texture: 'Gel',
        finish: 'Matte',
        isWaterResistant: true,
        skinTypeLevels: {'oily': 1.0},
        skinConcernStrengths: {'acne': 0.85},
      );

      final result = EvaluationScoringEngine.evaluate(
        input: const EvaluationInput(
          product: weakProduct,
          skinType: oilySkin,
          skinConcerns: [acneConcern],
          activityCode: 'sport',
          texturePreferenceCode: 'gel',
          finishPreferenceCode: 'matte',
          locationName: 'Surabaya',
          uvIndex: 9.0,
          uvRiskLevel: 'very_high',
          usageTimeCode: 'realtime',
          isForecastUv: false,
        ),
        catalog: const [weakProduct, betterProduct],
      );

      expect(result.matchScore, 0);
      expect(result.verdict, EvaluationVerdict.reconsider);
      expect(result.alternatives.length, 1);
      expect(result.alternatives.first.product.productId, 'p3');
      expect(result.alternatives.first.score, greaterThan(90));
    });

    test('gives partial credit for assumed PA, neighboring finish, and none concern', () {
      const product = EvaluationProduct(
        productId: 'p4',
        brandName: 'Brand D',
        productName: 'Daily Serum SPF 30',
        bpomNumber: 'NA18240100004',
        spf: 30,
        paGrade: 'PA+++',
        paIsAssumed: true,
        texture: 'Serum',
        finish: 'Natural',
        isWaterResistant: false,
        skinTypeLevels: {'all_skin_types': 0.7},
      );

      final result = EvaluationScoringEngine.evaluate(
        input: const EvaluationInput(
          product: product,
          skinType: oilySkin,
          skinConcerns: [noneConcern],
          activityCode: 'outdoor_light',
          texturePreferenceCode: 'gel',
          finishPreferenceCode: 'matte',
          locationName: 'Bandung',
          uvIndex: 4.5,
          uvRiskLevel: 'moderate',
          usageTimeCode: 'realtime',
          isForecastUv: false,
        ),
      );

      // UV: 0.75 * 25 = 18.75
      // Skin: 0.6 * 25 = 15.0 (capped at 0.6 for neutral/all_skin_types)
      // Activity: 0.5 * 20 = 10.0
      // Concern (none): 1.0 * 10 = 10.0
      // Texture (serum in gel group): 0.5 * 10 = 5.0
      // Finish (natural neighbor of matte): 0.5 * 10 = 5.0
      // Total = 63.75 -> 64
      expect(result.matchScore, 64);
      expect(result.verdict, EvaluationVerdict.suitable);
    });

    test('provides localized evaluation verdict labels and non-medical disclaimer', () {
      final id = AppStrings(isEnglish: false);
      final en = AppStrings(isEnglish: true);

      expect(id.common.navEvaluate, 'Evaluasi');
      expect(en.common.navEvaluate, 'Evaluate');
      expect(
        id.evaluation.verdictLabel(EvaluationVerdict.reconsider),
        'Perlu Dipertimbangkan Kembali',
      );
      expect(
        en.evaluation.verdictLabel(EvaluationVerdict.reconsider),
        'Needs Reconsideration',
      );
      expect(id.evaluation.disclaimerBody, contains('diagnosis medis'));
      expect(en.evaluation.disclaimerBody, contains('medical'));
    });
  });
}
