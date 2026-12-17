import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/features/home/models/product_filter.dart';

void main() {
  final sampleProducts = <Map<String, dynamic>>[
    {
      'product_code': 'S001',
      'brand_name': 'Azarine',
      'product_name': 'Hydrasoothe Sunscreen Gel SPF 45 PA++++',
      'spf': 45,
      'pa_grade': 'PA++++',
      'sunscreen_type': 'chemical',
      'texture': 'gel',
      'finish': 'natural',
    },
    {
      'product_code': 'S002',
      'brand_name': 'Labore',
      'product_name': 'BiomeRepair Physical Sunscreen SPF 50+ PA++++',
      'spf': 50,
      'pa_grade': 'PA++++',
      'sunscreen_type': 'physical',
      'texture': 'cream',
      'finish': 'matte',
    },
    {
      'product_code': 'S003',
      'brand_name': 'Wardah',
      'product_name': 'UV Shield Active Protection Serum SPF 50 PA++++',
      'spf': 50,
      'pa_grade': 'PA++++',
      'sunscreen_type': 'hybrid',
      'texture': 'serum',
      'finish': 'dewy',
    },
    {
      'product_code': 'S004',
      'brand_name': 'Azarine',
      'product_name': 'Calm My Acne Sunscreen Moisturiser SPF 35 PA+++',
      'spf': 35,
      'pa_grade': 'PA+++',
      'sunscreen_type': 'chemical',
      'texture': 'gel',
      'finish': 'natural',
    },
  ];

  group('ProductFilter', () {
    test('returns all products and accurate category counts with default filter', () {
      const filter = ProductFilter();

      expect(filter.apply(sampleProducts).length, 4);
      expect(filter.hasAnyFilter, isFalse);

      final counts = filter.countByCategory(sampleProducts);
      expect(counts[ProductCategoryTab.all], 4);
      expect(counts[ProductCategoryTab.chemical], 2);
      expect(counts[ProductCategoryTab.physical], 1);
      expect(counts[ProductCategoryTab.hybrid], 1);
    });

    test('filters by search query across brand and product name', () {
      const filter = ProductFilter(searchQuery: 'azarine');

      final results = filter.apply(sampleProducts);
      expect(results.length, 2);
      expect(
        results.every((p) => p['brand_name'] == 'Azarine'),
        isTrue,
      );

      final counts = filter.countByCategory(sampleProducts);
      expect(counts[ProductCategoryTab.all], 2);
      expect(counts[ProductCategoryTab.chemical], 2);
      expect(counts[ProductCategoryTab.physical], 0);
    });

    test('filters by category tab and sheet filters together', () {
      const filter = ProductFilter(
        category: ProductCategoryTab.chemical,
        minSpf: 45,
        textures: {'gel'},
        finishes: {'natural'},
      );

      final results = filter.apply(sampleProducts);
      expect(results.length, 1);
      expect(results.first['product_code'], 'S001');
      expect(filter.activeSheetFilterCount, 3);
    });

    test('sorts by highest SPF and alphabetically', () {
      const bySpf = ProductFilter(sortBy: ProductSortOption.highestSpf);
      final spfResults = bySpf.apply(sampleProducts);
      expect(spfResults.first['spf'], 50);
      expect(spfResults.last['spf'], 35);

      const byName = ProductFilter(sortBy: ProductSortOption.nameAsc);
      final nameResults = byName.apply(sampleProducts);
      expect(nameResults.first['product_code'], 'S002');
      expect(nameResults.last['product_code'], 'S003');
    });

    test('clearSheetFilters preserves search and category tab', () {
      const filter = ProductFilter(
        searchQuery: 'sunscreen',
        category: ProductCategoryTab.hybrid,
        minSpf: 50,
        paGrade: 'PA++++',
        textures: {'serum'},
        sortBy: ProductSortOption.nameAsc,
      );

      final cleared = filter.clearSheetFilters();
      expect(cleared.searchQuery, 'sunscreen');
      expect(cleared.category, ProductCategoryTab.hybrid);
      expect(cleared.hasSheetFilters, isFalse);
      expect(cleared.activeSheetFilterCount, 0);
    });
  });
}
