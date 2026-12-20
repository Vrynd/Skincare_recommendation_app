import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';

void main() {
  Map<String, dynamic> makeProduct({
    required String id,
    required String brand,
    required String type,
    required int spf,
  }) {
    return {
      'product_id': id,
      'brand_name': brand,
      'product_name': '$brand Sunscreen $id',
      'sunscreen_type': type,
      'spf': spf,
      'pa_grade': 'PA++++',
    };
  }

  group('RecommendationProvider.getHomeShowcaseSunscreens', () {
    test('interleaves chemical, hybrid, and physical with distinct brands', () {
      final provider = RecommendationProvider(
        initialSunscreens: [
          makeProduct(id: 'c1', brand: 'Wardah', type: 'chemical', spf: 50),
          makeProduct(id: 'c2', brand: 'Azarine', type: 'chemical', spf: 45),
          makeProduct(id: 'c3', brand: 'Skin1004', type: 'chemical', spf: 50),
          makeProduct(id: 'c4', brand: 'Biore', type: 'chemical', spf: 50),
          makeProduct(id: 'h1', brand: 'Skintific', type: 'hybrid', spf: 50),
          makeProduct(id: 'h2', brand: 'Skin Aqua', type: 'hybrid', spf: 50),
          makeProduct(id: 'h3', brand: 'Skin Aqua', type: 'hybrid', spf: 50),
          makeProduct(id: 'h4', brand: 'The Originote', type: 'hybrid', spf: 50),
          makeProduct(id: 'p1', brand: 'Acnes', type: 'physical', spf: 50),
          makeProduct(id: 'p2', brand: 'Labore', type: 'physical', spf: 50),
        ],
      );

      final showcase = provider.getHomeShowcaseSunscreens(6.5, limit: 8);

      expect(showcase.length, 8);
      expect(
        showcase.map((e) => e['sunscreen_type']).toList(),
        [
          'chemical',
          'hybrid',
          'physical',
          'chemical',
          'hybrid',
          'physical',
          'chemical',
          'hybrid',
        ],
      );
      // Should skip duplicate brand h3 ("Skin Aqua") and pick h4 ("The Originote")
      expect(showcase.map((e) => e['product_id']).toList(), [
        'c1',
        'h1',
        'p1',
        'c2',
        'h2',
        'p2',
        'c3',
        'h4',
      ]);
    });

    test('prioritizes highProtection (SPF >= 45) for UV > 2.0 before fallback', () {
      final provider = RecommendationProvider(
        initialSunscreens: [
          makeProduct(id: 'low1', brand: 'Emina', type: 'chemical', spf: 30),
          makeProduct(id: 'low2', brand: 'Somethinc', type: 'hybrid', spf: 40),
          makeProduct(id: 'high1', brand: 'Wardah', type: 'chemical', spf: 50),
          makeProduct(id: 'high2', brand: 'Labore', type: 'physical', spf: 50),
        ],
      );

      final showcase = provider.getHomeShowcaseSunscreens(5.0, limit: 4);

      expect(showcase.map((e) => e['product_id']).toList(), [
        'high1',
        'high2',
        'low1',
        'low2',
      ]);
    });
  });
}
