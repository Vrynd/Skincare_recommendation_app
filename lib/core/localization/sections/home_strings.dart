import 'package:recommendation_app/features/home/models/product_filter.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';

/// Kumpulan teks untuk fitur Beranda, Katalog Produk, Detail Produk, dan Favorit.
class HomeStrings {
  final bool isEn;

  const HomeStrings({required this.isEn});

  String get greetingMorning => isEn ? 'Good morning 👋' : 'Selamat pagi 👋';
  String get greetingAfternoon =>
      isEn ? 'Good afternoon 🌤️' : 'Selamat siang 🌤️';
  String get greetingEvening => isEn ? 'Good evening ⛅' : 'Selamat sore ⛅';
  String get greetingNight => isEn ? 'Good night 🌙' : 'Selamat malam 🌙';

  String get currentLocationLabel =>
      isEn ? 'Your Current Location' : 'Lokasi Anda Saat Ini';
  String get locSearching => isEn ? 'Finding location...' : 'Mencari lokasi...';
  String get locEnableGps =>
      isEn ? 'Enable Device GPS' : 'Aktifkan GPS Perangkat';
  String get locPermissionDenied =>
      isEn ? 'Location Permission Denied' : 'Izin Lokasi Ditolak';
  String get locFailed =>
      isEn ? 'Failed to load location' : 'Gagal memuat lokasi';
  String get locUnknown =>
      isEn ? 'Unknown location' : 'Lokasi tidak dikenal';
  String get locNotDetected =>
      isEn ? 'Location not detected' : 'Lokasi tidak terdeteksi';
  String get locAddressFailed =>
      isEn ? 'Failed to load address' : 'Gagal memuat alamat';

  String localizeLocation(String raw) {
    switch (raw) {
      case 'Mencari lokasi...':
        return locSearching;
      case 'Aktifkan GPS Perangkat':
        return locEnableGps;
      case 'Izin Lokasi Ditolak':
        return locPermissionDenied;
      case 'Gagal memuat lokasi':
        return locFailed;
      case 'Lokasi tidak dikenal':
        return locUnknown;
      case 'Lokasi tidak terdeteksi':
        return locNotDetected;
      case 'Gagal memuat alamat':
        return locAddressFailed;
      default:
        return raw;
    }
  }

  String get uvSectionTitle =>
      isEn ? 'Ultraviolet Index' : 'Indeks Ultraviolet';
  String get uvRiskCategoryLabel => isEn ? 'Risk Category' : 'Kategori Risiko';
  String get uvProtectionLabel => isEn ? 'Protection' : 'Proteksi';
  String get uvForecastTitle =>
      isEn ? 'Today\'s Forecast' : 'Prakiraan Hari Ini';

  String uvRiskName(UVRiskLevel level) {
    switch (level) {
      case UVRiskLevel.low:
        return isEn ? 'Low' : 'Rendah';
      case UVRiskLevel.moderate:
        return isEn ? 'Moderate' : 'Sedang';
      case UVRiskLevel.high:
        return isEn ? 'High' : 'Tinggi';
      case UVRiskLevel.veryHigh:
        return isEn ? 'Very High' : 'Sangat Tinggi';
      case UVRiskLevel.extreme:
        return isEn ? 'Extreme' : 'Ekstrem';
    }
  }

  String uvRiskDescription(UVRiskLevel level) {
    switch (level) {
      case UVRiskLevel.low:
        return isEn
            ? 'Minimal danger from UV exposure for the average person.'
            : 'Risiko bahaya minimal bagi rata-rata orang.';
      case UVRiskLevel.moderate:
        return isEn
            ? 'Moderate risk of harm from unprotected sun exposure.'
            : 'Risiko bahaya sedang akibat paparan matahari tanpa pelindung.';
      case UVRiskLevel.high:
        return isEn
            ? 'High risk of harm. Skin protection is required.'
            : 'Risiko bahaya tinggi. Diperlukan perlindungan kulit.';
      case UVRiskLevel.veryHigh:
        return isEn
            ? 'Very high risk of harm. Extra protection is essential.'
            : 'Risiko bahaya sangat tinggi. Perlindungan ekstra sangat penting.';
      case UVRiskLevel.extreme:
        return isEn
            ? 'Extremely high risk of harm. Avoid unprotected sun exposure.'
            : 'Risiko bahaya luar biasa tinggi. Hindari terpapar matahari tanpa pelindung lengkap.';
    }
  }

  String get uvSafe => isEn ? 'Safe' : 'Aman';
  String get minutesUnit => isEn ? 'Min' : 'Menit';

  String localizeSunburnText(String raw) {
    if (raw == 'Aman') return uvSafe;
    if (raw.endsWith(' Menit')) {
      final mins = raw.replaceAll(' Menit', '').trim();
      return '$mins $minutesUnit';
    }
    return raw;
  }

  // Home & Catalog
  String get productListTitle => isEn ? 'Product List' : 'Daftar Produk';
  String get productListSubtitle => isEn
      ? 'Curated sunscreen collection for your daily skin protection'
      : 'Koleksi sunscreen pilihan untuk perlindungan kulit harian Anda';
  String get viewAllProducts =>
      isEn ? 'View All Products' : 'Lihat Semua Produk';

  String get catalogSearchCompactHint =>
      isEn ? 'Search brands or products...' : 'Cari merek atau produk...';
  String get catalogSearchHint => isEn
      ? 'Search brands or sunscreen names...'
      : 'Cari merek atau nama sunscreen...';
  String showingProductsCount(int count) =>
      isEn ? 'Showing $count products' : 'Menampilkan $count produk';
  String get resetFilter => isEn ? 'Reset Filter' : 'Reset Filter';
  String get resetAllFilters =>
      isEn ? 'Reset All Filters' : 'Reset Semua Filter';
  String get catalogEmptyTitle =>
      isEn ? 'Products Unavailable' : 'Produk Belum Tersedia';
  String get catalogEmptyDesc => isEn
      ? 'The sunscreen product list could not be loaded right now.'
      : 'Daftar produk sunscreen belum dapat dimuat saat ini.';
  String get catalogNotFoundTitle =>
      isEn ? 'No Products Found' : 'Produk Tidak Ditemukan';
  String get catalogNotFoundDesc => isEn
      ? 'No sunscreen matches your search or selected filters.'
      : 'Tidak ada sunscreen yang cocok dengan pencarian atau filter yang dipilih.';

  // Filters & Sort
  String sunscreenTypeFilterLabel(ProductCategoryTab filter) {
    switch (filter) {
      case ProductCategoryTab.all:
        return isEn ? 'All' : 'Semua';
      case ProductCategoryTab.chemical:
        return 'Chemical';
      case ProductCategoryTab.physical:
        return 'Physical';
      case ProductCategoryTab.hybrid:
        return 'Hybrid';
    }
  }

  String productSortLabel(ProductSortOption option) {
    switch (option) {
      case ProductSortOption.uvPriority:
        return isEn ? 'UV Recommended' : 'Rekomendasi UV';
      case ProductSortOption.highestSpf:
        return isEn ? 'Highest SPF' : 'SPF Tertinggi';
      case ProductSortOption.nameAsc:
        return isEn ? 'Name A–Z' : 'Nama A–Z';
    }
  }

  String get filterSheetTitle => isEn ? 'Filter Products' : 'Filter Produk';
  String get filterSortBy => isEn ? 'Sort By' : 'Urutkan';
  String get filterMinSpf => isEn ? 'Minimum SPF' : 'Minimal SPF';
  String get filterPaGrade => isEn ? 'PA Grade' : 'Tingkat PA';
  String get filterTexture => isEn ? 'Texture' : 'Tekstur';
  String get filterFinish => isEn ? 'Finish' : 'Hasil Akhir';
  String showMatchingProducts(int count) =>
      isEn ? 'Show $count Products' : 'Tampilkan $count Produk';

  // Product Detail
  String get detailNotFoundTitle =>
      isEn ? 'Product Not Found' : 'Produk Tidak Ditemukan';
  String get detailNotFoundDesc => isEn
      ? 'Sunscreen product details could not be found at this time.'
      : 'Informasi produk sunscreen tidak dapat ditemukan saat ini.';
  String bpomCopied(String bpom) => isEn
      ? 'BPOM No. $bpom copied'
      : 'No. BPOM $bpom berhasil disalin';
  String get specSunscreenType =>
      isEn ? 'Sunscreen Type' : 'Tipe Sunscreen';
  String get specSpfLevel => isEn ? 'SPF Level' : 'Kadar SPF';
  String get specPaGrade => 'PA Grade';
  String get specTexture => isEn ? 'Texture' : 'Tekstur';
  String get specFinish => 'Finish';
  String get claimsTitle => isEn ? 'Product Claims' : 'Klaim Produk';
  String get suitableSkinTypesTitle =>
      isEn ? 'Suitable for Skin Types' : 'Cocok untuk Jenis Kulit';
  String get skinConcernsTitle =>
      isEn ? 'Targets Skin Concerns' : 'Mengatasi Masalah Kulit';
  String get skinConcernsEmpty => isEn
      ? 'No specific skin concern claims (focuses on daily UV protection).'
      : 'Tidak ada klaim masalah kulit spesifik (fokus perlindungan UV harian).';
  String get ingredientsTitle =>
      isEn ? 'Product Ingredients' : 'Kandungan Produk';
  String get ingredientsEmpty => isEn
      ? 'Ingredient composition information is not available yet.'
      : 'Informasi komposisi kandungan belum tersedia.';
  String get ingredientsActive => isEn ? 'Active Ingredients' : 'Bahan Aktif';
  String get ingredientsUvFilter => isEn ? 'UV Filters' : 'Filter UV';
  String get ingredientsOther =>
      isEn ? 'Additives & Others' : 'Bahan Tambahan & Lainnya';
  String get ingredientsAlertNote => isEn
      ? 'Yellow highlights indicate ingredients that may trigger sensitivity (such as alcohol, fragrance, or certain preservatives).'
      : 'Sorotan kuning menandakan bahan yang berpotensi memicu sensitivitas (seperti alkohol, pewangi, atau pengawet tertentu).';

  // Favorites
  String get favoritesTitle => isEn ? 'Favorites' : 'Favorit';
  String get favoritesClearTitle =>
      isEn ? 'Clear All Favorites' : 'Hapus Semua Favorit';
  String get favoritesClearDesc => isEn
      ? 'Are you sure you want to remove all sunscreen products from your favorites?'
      : 'Apakah Anda yakin ingin menghapus seluruh produk sunscreen dari daftar favorit?';
  String get favoritesClearConfirm => isEn ? 'Yes, Delete' : 'Ya, Hapus';
  String get favoritesEmptyTitle =>
      isEn ? 'No Favorite Products Yet' : 'Belum Ada Produk Favorit';
  String get favoritesEmptyDesc => isEn
      ? 'Tap the bookmark icon on a sunscreen product to save it on this page.'
      : 'Ketuk ikon bookmark pada produk sunscreen untuk menyimpannya di halaman ini.';
  String get favoritesBrowseAction =>
      isEn ? 'Browse Products' : 'Jelajahi Daftar Produk';
  String get favoritesRemovedToast =>
      isEn ? 'Product removed from favorites' : 'Produk dihapus dari favorit';
}
