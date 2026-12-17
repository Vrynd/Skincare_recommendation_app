import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/features/home/models/product_detail.dart';

void main() {
  group('ProductDetailModel', () {
    test('parses flat mapped product data and localizes labels', () {
      final model = ProductDetailModel.fromMap({
        'product_id': 'id-001',
        'product_code': 'S040',
        'brand_name': 'Bioderma',
        'product_name': 'Photoderm Aquafluide SPF 50+',
        'bpom_number': 'NC14231700025',
        'spf': 50,
        'pa_grade': 'PA++++',
        'sunscreen_type': 'chemical',
        'texture': 'lotion',
        'finish': 'matte',
        'is_water_resistant': true,
        'is_very_water_resistant': false,
        'is_non_comedogenic': true,
        'is_oil_free': true,
        'skin_types': ['oily', 'sensitive'],
        'skin_concerns': ['acne', 'hyperpigmentation'],
        'ingredients': [
          {'code': 'ectoin', 'name': 'Ectoin', 'category': 'active'},
          {'code': 'tinosorb_s', 'name': 'Tinosorb S', 'category': 'uv_filter'},
          {'code': 'fragrance', 'name': 'Fragrance', 'category': 'other'},
        ],
      });

      expect(model.brandName, 'Bioderma');
      expect(model.bpomNumber, 'NC14231700025');
      expect(model.sunscreenTypeLabel, 'Chemical');
      expect(model.textureLabel, 'Lotion');
      expect(model.finishLabel, 'Matte');
      expect(model.isWaterResistant, isTrue);
      expect(model.isVeryWaterResistant, isFalse);
      expect(model.isNonComedogenic, isTrue);
      expect(model.isOilFree, isTrue);
      expect(model.displaySkinTypes, ['Kulit Berminyak', 'Kulit Sensitif']);
      expect(model.displaySkinConcerns, ['Kulit Berjerawat', 'Kulit Kusam']);
      expect(model.activeIngredients.map((e) => e.name), ['Ectoin']);
      expect(model.uvFilterIngredients.map((e) => e.name), ['Tinosorb S']);
      expect(model.otherIngredients.map((e) => e.name), ['Fragrance']);
      expect(model.otherIngredients.first.isSensitiveNotice, isTrue);
      expect(model.activeIngredients.first.isSensitiveNotice, isFalse);
    });

    test('parses nested Supabase join format and handles missing fields', () {
      final model = ProductDetailModel.fromMap({
        'product_id': 'id-002',
        'product_code': 'S049',
        'brand_name': 'Moell',
        'product_name': 'Physical Sunscreen SPF 50+ PA++++',
        'bpom_number': '',
        'spf': 50,
        'pa_grade': 'PA++++',
        'sunscreen_type': 'physical',
        'texture': 'cream',
        'finish': 'tone_up',
        'product_skin_types': [
          {
            'skin_types': {'skin_type_code': 'dry', 'skin_type_name': 'Dry'},
          },
        ],
        'product_skin_concerns': [],
        'product_ingredients': [
          {
            'ingredients': {
              'ingredient_code': 'zinc_oxide',
              'ingredient_name': 'Zinc Oxide',
              'category': 'uv_filter',
            },
          },
          {
            'ingredients': {
              'ingredient_code': 'alcohol_denat',
              'ingredient_name': 'Alcohol Denat',
              'category': 'solvent',
            },
          },
        ],
      });

      expect(model.bpomNumber, '-');
      expect(model.sunscreenTypeLabel, 'Physical');
      expect(model.finishLabel, 'Tone-Up');
      expect(model.isWaterResistant, isFalse);
      expect(model.displaySkinTypes, ['Kulit Kering']);
      expect(model.displaySkinConcerns, isEmpty);
      expect(model.uvFilterIngredients.map((e) => e.name), ['Zinc Oxide']);
      expect(model.otherIngredients.first.isSensitiveNotice, isTrue);
    });
  });
}
