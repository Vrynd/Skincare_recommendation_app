enum ProductCategoryTab {
  all('Semua', null),
  chemical('Chemical', 'chemical'),
  physical('Physical', 'physical'),
  hybrid('Hybrid', 'hybrid');

  final String label;
  final String? value;

  const ProductCategoryTab(this.label, this.value);
}

enum ProductSortOption {
  uvPriority('Rekomendasi UV'),
  highestSpf('SPF Tertinggi'),
  nameAsc('Nama A–Z');

  final String label;

  const ProductSortOption(this.label);
}

class ProductFilter {
  final String searchQuery;
  final ProductCategoryTab category;
  final int? minSpf;
  final String? paGrade;
  final Set<String> textures;
  final Set<String> finishes;
  final ProductSortOption sortBy;

  const ProductFilter({
    this.searchQuery = '',
    this.category = ProductCategoryTab.all,
    this.minSpf,
    this.paGrade,
    this.textures = const {},
    this.finishes = const {},
    this.sortBy = ProductSortOption.uvPriority,
  });

  int get activeSheetFilterCount {
    int count = 0;
    if (minSpf != null) count++;
    if (paGrade != null) count++;
    if (textures.isNotEmpty) count += textures.length;
    if (finishes.isNotEmpty) count += finishes.length;
    if (sortBy != ProductSortOption.uvPriority) count++;
    return count;
  }

  bool get hasSheetFilters => activeSheetFilterCount > 0;

  bool get hasAnyFilter =>
      searchQuery.trim().isNotEmpty ||
      category != ProductCategoryTab.all ||
      hasSheetFilters;

  ProductFilter copyWith({
    String? searchQuery,
    ProductCategoryTab? category,
    int? minSpf,
    bool clearMinSpf = false,
    String? paGrade,
    bool clearPaGrade = false,
    Set<String>? textures,
    Set<String>? finishes,
    ProductSortOption? sortBy,
  }) {
    return ProductFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      category: category ?? this.category,
      minSpf: clearMinSpf ? null : (minSpf ?? this.minSpf),
      paGrade: clearPaGrade ? null : (paGrade ?? this.paGrade),
      textures: textures ?? this.textures,
      finishes: finishes ?? this.finishes,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  ProductFilter clearSheetFilters() {
    return copyWith(
      clearMinSpf: true,
      clearPaGrade: true,
      textures: const {},
      finishes: const {},
      sortBy: ProductSortOption.uvPriority,
    );
  }

  ProductFilter resetAll() => const ProductFilter();

  /// Menyaring daftar produk tanpa filter kategori tab (untuk menghitung jumlah per tab secara akurat).
  List<Map<String, dynamic>> applyWithoutCategory(
    List<Map<String, dynamic>> products,
  ) {
    final query = searchQuery.trim().toLowerCase();

    return products.where((product) {
      if (query.isNotEmpty) {
        final name = (product['product_name'] as String? ?? '').toLowerCase();
        final brand = (product['brand_name'] as String? ?? '').toLowerCase();
        if (!name.contains(query) && !brand.contains(query)) {
          return false;
        }
      }

      if (minSpf != null) {
        final spf = product['spf'] as int? ?? 0;
        if (spf < minSpf!) return false;
      }

      if (paGrade != null) {
        final pa = (product['pa_grade'] as String? ?? '').trim().toUpperCase();
        if (pa != paGrade!.toUpperCase()) return false;
      }

      if (textures.isNotEmpty) {
        final texture =
            (product['texture'] as String? ?? '').trim().toLowerCase();
        if (!textures.contains(texture)) return false;
      }

      if (finishes.isNotEmpty) {
        final finish =
            (product['finish'] as String? ?? '').trim().toLowerCase();
        if (!finishes.contains(finish)) return false;
      }

      return true;
    }).toList();
  }

  /// Menyaring sekaligus mengurutkan daftar produk sesuai seluruh filter aktif.
  List<Map<String, dynamic>> apply(List<Map<String, dynamic>> products) {
    final baseFiltered = applyWithoutCategory(products);

    final categoryFiltered = category == ProductCategoryTab.all
        ? baseFiltered
        : baseFiltered.where((product) {
            final type =
                (product['sunscreen_type'] as String? ?? '').toLowerCase();
            return type == category.value;
          }).toList();

    switch (sortBy) {
      case ProductSortOption.uvPriority:
        return categoryFiltered;
      case ProductSortOption.highestSpf:
        return [...categoryFiltered]..sort((a, b) {
          final spfA = a['spf'] as int? ?? 0;
          final spfB = b['spf'] as int? ?? 0;
          final spfCmp = spfB.compareTo(spfA);
          if (spfCmp != 0) return spfCmp;
          return (a['product_name'] as String? ?? '')
              .compareTo(b['product_name'] as String? ?? '');
        });
      case ProductSortOption.nameAsc:
        return [...categoryFiltered]..sort((a, b) {
          final nameA = (a['product_name'] as String? ?? '').toLowerCase();
          final nameB = (b['product_name'] as String? ?? '').toLowerCase();
          return nameA.compareTo(nameB);
        });
    }
  }

  /// Menghitung jumlah produk per tab kategori berdasarkan filter pencarian & sheet aktif.
  Map<ProductCategoryTab, int> countByCategory(
    List<Map<String, dynamic>> products,
  ) {
    final base = applyWithoutCategory(products);
    final counts = <ProductCategoryTab, int>{
      ProductCategoryTab.all: base.length,
      ProductCategoryTab.chemical: 0,
      ProductCategoryTab.physical: 0,
      ProductCategoryTab.hybrid: 0,
    };

    for (final product in base) {
      final type = (product['sunscreen_type'] as String? ?? '').toLowerCase();
      if (type == 'chemical') {
        counts[ProductCategoryTab.chemical] =
            (counts[ProductCategoryTab.chemical] ?? 0) + 1;
      } else if (type == 'physical') {
        counts[ProductCategoryTab.physical] =
            (counts[ProductCategoryTab.physical] ?? 0) + 1;
      } else if (type == 'hybrid') {
        counts[ProductCategoryTab.hybrid] =
            (counts[ProductCategoryTab.hybrid] ?? 0) + 1;
      }
    }

    return counts;
  }

  static String formatTextureLabel(String raw) {
    const labels = {
      'gel': 'Gel',
      'cream': 'Cream',
      'lotion': 'Lotion',
      'serum': 'Serum',
      'milk': 'Milk',
      'watery': 'Watery',
      'stick': 'Stick',
      'spray': 'Spray',
      'mist': 'Mist',
    };
    return labels[raw.toLowerCase()] ??
        (raw.isEmpty
            ? raw
            : '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}');
  }

  static String formatFinishLabel(String raw) {
    const labels = {
      'matte': 'Matte',
      'dewy': 'Dewy',
      'natural': 'Natural',
      'tone_up': 'Tone-Up',
    };
    return labels[raw.toLowerCase()] ??
        (raw.isEmpty
            ? raw
            : '${raw[0].toUpperCase()}${raw.substring(1).toLowerCase()}');
  }
}
