import 'package:flutter/material.dart';
import 'package:recommendation_app/features/rekomendasi/models/recommendation_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/ingredient_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/recommendation_result_model.dart';
import 'package:recommendation_app/features/rekomendasi/services/recommendation_service.dart';

/// Provider yang mengelola status state untuk formulir dan riwayat rekomendasi skincare.
class RecommendationProvider extends ChangeNotifier {
  final RecommendationService _recommendationService = RecommendationService();

  RecommendationProvider({List<Map<String, dynamic>>? initialSunscreens})
      : _dbSunscreens = List<Map<String, dynamic>>.from(
          initialSunscreens ?? const [],
        );

  // State Pilihan Formulir (Dinamis)
  List<SkinTypeModel> _skinTypes = [];
  List<SkinConcernModel> _skinConcerns = [];
  List<IngredientModel> _ingredients = [];

  // State Riwayat Rekomendasi
  Map<String, int> _categoryCounts = {
    'Cleanser': 0,
    'Toner': 0,
    'Serum': 0,
    'Moisture': 0,
    'Sunscreen': 0,
  };
  List<RecommendationModel> _recommendations = [];

  // State Hasil Rekomendasi Sesi Terkini (Dual-Mode)
  Map<String, dynamic>? _currentSessionDetails;
  List<Map<String, dynamic>> _currentSessionResults = [];
  RecommendationDualModeResponse? _latestResponse;
  List<SunscreenRecommendationItem> _routineResults = [];
  List<SunscreenRecommendationItem> _todayResults = [];
  UvDataModel? _uvData;
  int _selectedModeIndex = 0; // 0 = Rekomendasi Rutin, 1 = Proteksi Hari Ini

  // State Sunscreen Aktif dari DB untuk kalkulasi UV protection
  List<Map<String, dynamic>> _dbSunscreens = [];

  // State Umum Pemuatan & Error
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Getters Opsi Formulir
  List<SkinTypeModel> get skinTypes => _skinTypes;
  List<SkinConcernModel> get skinConcerns => _skinConcerns;
  List<IngredientModel> get ingredients => _ingredients;

  // Getters Riwayat & Status
  Map<String, int> get categoryCounts => _categoryCounts;
  List<RecommendationModel> get recommendations => _recommendations;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  // Getters Hasil Rekomendasi Sesi Terkini (Dual-Mode)
  Map<String, dynamic>? get currentSessionDetails => _currentSessionDetails;
  List<Map<String, dynamic>> get currentSessionResults => _currentSessionResults;
  RecommendationDualModeResponse? get latestResponse => _latestResponse;
  List<SunscreenRecommendationItem> get routineResults => _routineResults;
  List<SunscreenRecommendationItem> get todayResults => _todayResults;
  List<SunscreenRecommendationItem> get activeModeResults =>
      _selectedModeIndex == 0 ? _routineResults : _todayResults;
  int get selectedModeIndex => _selectedModeIndex;
  UvDataModel? get uvData => _uvData;
  bool get isRoutineMode => _selectedModeIndex == 0;
  List<Map<String, dynamic>> get dbSunscreens => _dbSunscreens;

  /// Mengubah mode aktif antara Rekomendasi Rutin (0) dan Proteksi Hari Ini (1)
  void setSelectedModeIndex(int index) {
    if (_selectedModeIndex != index) {
      _selectedModeIndex = index;
      _updateCurrentSessionResults();
      notifyListeners();
    }
  }

  void _updateCurrentSessionResults() {
    final activeList = _selectedModeIndex == 0 ? _routineResults : _todayResults;
    if (activeList.isNotEmpty) {
      _currentSessionResults = activeList.map((e) => e.toMap()).toList();
    }
  }

  /// Memuat semua data master opsi formulir (dengan caching RAM)
  Future<void> loadFormOptions({bool force = false}) async {
    // Jika tidak force refresh dan data sudah ada di RAM, langsung return
    if (!force &&
        _skinTypes.isNotEmpty &&
        _skinConcerns.isNotEmpty &&
        _ingredients.isNotEmpty) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _recommendationService.fetchSkinTypes(),
        _recommendationService.fetchSkinConcerns(),
        _recommendationService.fetchIngredients(),
      ]);

      _skinTypes = results[0] as List<SkinTypeModel>;
      _skinConcerns = results[1] as List<SkinConcernModel>;
      _ingredients = results[2] as List<IngredientModel>;
    } catch (e) {
      _errorMessage = 'Gagal memuat pilihan formulir rekomendasi.';
      debugPrint('RecommendationProvider loadFormOptions error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengirimkan data formulir rekomendasi terpilih pengguna
  Future<String?> submitRecommendation({
    required String userId,
    required String skinTypeId,
    required String usageTime,
    required String allergyStatus,
    required String activity,
    required String? texturePreference,
    required String? finishPreference,
    required List<String> selectedConcernIds,
    required List<String> avoidedIngredientIds,
    String? mode,
    String? locationName,
    double? latitude,
    double? longitude,
    double? uvIndex,
    String? uvRiskLevel,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _recommendationService.submitRecommendations(
        userId: userId,
        skinTypeId: skinTypeId,
        usageTime: usageTime,
        allergyStatus: allergyStatus,
        activity: activity,
        texturePreference: texturePreference,
        finishPreference: finishPreference,
        selectedConcernIds: selectedConcernIds,
        avoidedIngredientIds: avoidedIngredientIds,
        mode: mode,
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        uvIndex: uvIndex,
        uvRiskLevel: uvRiskLevel,
      );

      _latestResponse = response;
      _routineResults = response.routineResults;
      _todayResults = response.todayResults;
      _uvData = response.uvData;
      _updateCurrentSessionResults();

      // Perbarui riwayat rekomendasi dan jumlah kategori di background
      await fetchCategoryCounts(userId);

      return response.sessionId;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      debugPrint('RecommendationProvider submitRecommendation error: $e');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Memperbarui jumlah produk unik per kategori dan riwayat rekomendasi dengan mengambil data terbaru
  Future<void> fetchCategoryCounts(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final recs = await _recommendationService.fetchRecommendations(userId);
      _recommendations = recs;

      final counts = {
        'Cleanser': 0,
        'Toner': 0,
        'Serum': 0,
        'Moisture': 0,
        'Sunscreen': 0,
      };

      for (final rec in recs) {
        final cat = rec.category.toLowerCase();
        if (cat == 'cleanser') counts['Cleanser'] = (counts['Cleanser'] ?? 0) + 1;
        if (cat == 'toner') counts['Toner'] = (counts['Toner'] ?? 0) + 1;
        if (cat == 'serum') counts['Serum'] = (counts['Serum'] ?? 0) + 1;
        if (cat == 'moisturizer' || cat == 'moisture') {
          counts['Moisture'] = (counts['Moisture'] ?? 0) + 1;
        }
        if (cat == 'sunscreen') counts['Sunscreen'] = (counts['Sunscreen'] ?? 0) + 1;
      }

      _categoryCounts = counts;

      // Ambil produk sunscreen aktif dari database untuk integrasi UV protection
      final suns = await _recommendationService.fetchActiveSunscreens();
      _dbSunscreens = suns;
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat rekomendasi.';
      debugPrint('RecommendationProvider fetchCategoryCounts error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat hasil rekomendasi untuk sesi tertentu
  Future<void> loadSessionResults(String sessionId) async {
    _isLoading = true;
    _errorMessage = null;
    _currentSessionDetails = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _recommendationService.fetchSessionDetails(sessionId),
        _recommendationService.fetchSessionResults(sessionId),
      ]);

      _currentSessionDetails = results[0] as Map<String, dynamic>?;

      // Jika sesi saat ini cocok dengan respons edge function terbaru yang memuat dual-mode lengkap
      if (_latestResponse != null && _latestResponse!.sessionId == sessionId) {
        _routineResults = _latestResponse!.routineResults;
        _todayResults = _latestResponse!.todayResults;
        _uvData = _latestResponse!.uvData;
      } else {
        // Fallback untuk riwayat yang dimuat dari database
        final dbList = results[1] as List<Map<String, dynamic>>;
        final items = dbList.map((m) => SunscreenRecommendationItem.fromJson(m)).toList();
        _routineResults = items;
        _todayResults = items;
      }

      _updateCurrentSessionResults();
    } catch (e) {
      _errorMessage = 'Gagal memuat hasil rekomendasi.';
      debugPrint('RecommendationProvider loadSessionResults error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menghapus item hasil rekomendasi dan memuat ulang status kategori
  Future<bool> deleteRecommendation(String resultId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _recommendationService.deleteRecommendationResult(resultId);
      // Panggil fetchCategoryCounts untuk sinkronisasi data riwayat terbaru
      await fetchCategoryCounts(userId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus riwayat rekomendasi.';
      debugPrint('RecommendationProvider deleteRecommendation error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat daftar semua sunscreen aktif dari database secara independen
  Future<void> fetchActiveSunscreens() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final suns = await _recommendationService.fetchActiveSunscreens();
      _dbSunscreens = suns;
    } catch (e) {
      _errorMessage = 'Gagal memuat produk sunscreen.';
      debugPrint('RecommendationProvider fetchActiveSunscreens error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengambil 1-3 produk sunscreen secara acak yang sesuai dengan indeks UV terkini
  List<Map<String, dynamic>> getRandomSunscreensForUv(double uvIndex, {int count = 3}) {
    if (_dbSunscreens.isEmpty) return [];

    // Filter produk berdasarkan Indeks UV
    // Jika UV Index tinggi (> 2.0), rekomendasikan sunscreen dengan SPF tinggi (>= 45)
    // Jika UV Index rendah (<= 2.0), SPF >= 30 sudah cukup.
    List<Map<String, dynamic>> filtered = _dbSunscreens.where((p) {
      final spf = p['spf'] as int? ?? 30;
      if (uvIndex > 2.0) {
        return spf >= 45;
      } else {
        return spf >= 30;
      }
    }).toList();

    // Fallback jika tidak ada yang cocok
    if (filtered.isEmpty) {
      filtered = [..._dbSunscreens];
    }

    // Mengacak daftar produk
    final list = [...filtered]..shuffle();
    return list.take(count).toList();
  }

  /// Mengambil detail produk dari cache memori berdasarkan ID
  Map<String, dynamic>? findSunscreenById(String productId) {
    for (final item in _dbSunscreens) {
      if (item['product_id']?.toString() == productId) {
        return item;
      }
    }
    return null;
  }

  /// Mengambil detail produk berdasarkan ID (dari cache atau Supabase)
  Future<Map<String, dynamic>?> fetchSunscreenById(String productId) async {
    final cached = findSunscreenById(productId);
    if (cached != null &&
        cached.containsKey('bpom_number') &&
        cached.containsKey('ingredients')) {
      return cached;
    }
    return _recommendationService.fetchProductById(productId);
  }

  /// Mengambil semua produk sunscreen aktif yang diprioritaskan sesuai indeks UV terkini
  List<Map<String, dynamic>> getSunscreensForUv(double uvIndex) {
    final (highProtection, regularProtection) = _partitionByUv(uvIndex);
    return [...highProtection, ...regularProtection];
  }

  /// Mengambil daftar ringkas produk untuk etalase Beranda dengan variasi tipe
  /// (Chemical, Hybrid, Physical) dan brand yang beragam sesuai indeks UV terkini.
  List<Map<String, dynamic>> getHomeShowcaseSunscreens(
    double uvIndex, {
    int limit = 8,
  }) {
    if (_dbSunscreens.isEmpty || limit <= 0) return [];

    final (highProtection, regularProtection) = _partitionByUv(uvIndex);
    final selected = <Map<String, dynamic>>[];
    final usedIds = <String>{};
    final usedBrands = <String>{};

    _fillDiverseShowcase(
      source: highProtection,
      target: selected,
      limit: limit,
      usedIds: usedIds,
      usedBrands: usedBrands,
    );

    if (selected.length < limit) {
      _fillDiverseShowcase(
        source: regularProtection,
        target: selected,
        limit: limit,
        usedIds: usedIds,
        usedBrands: usedBrands,
      );
    }

    return selected;
  }

  (List<Map<String, dynamic>>, List<Map<String, dynamic>>) _partitionByUv(
    double uvIndex,
  ) {
    if (_dbSunscreens.isEmpty) {
      return (const [], const []);
    }

    final highProtection = <Map<String, dynamic>>[];
    final regularProtection = <Map<String, dynamic>>[];

    for (final p in _dbSunscreens) {
      final spf = p['spf'] as int? ?? 30;
      if (uvIndex > 2.0) {
        if (spf >= 45) {
          highProtection.add(p);
        } else {
          regularProtection.add(p);
        }
      } else {
        if (spf >= 30 && spf <= 50) {
          highProtection.add(p);
        } else {
          regularProtection.add(p);
        }
      }
    }

    return (highProtection, regularProtection);
  }

  void _fillDiverseShowcase({
    required List<Map<String, dynamic>> source,
    required List<Map<String, dynamic>> target,
    required int limit,
    required Set<String> usedIds,
    required Set<String> usedBrands,
  }) {
    if (source.isEmpty || target.length >= limit) return;

    final buckets = <String, List<Map<String, dynamic>>>{
      'chemical': [],
      'hybrid': [],
      'physical': [],
      'other': [],
    };

    for (final product in source) {
      final id = (product['product_id'] ?? '').toString();
      if (id.isNotEmpty && usedIds.contains(id)) continue;

      final type = (product['sunscreen_type'] ?? '').toString().toLowerCase();
      if (buckets.containsKey(type)) {
        buckets[type]!.add(product);
      } else {
        buckets['other']!.add(product);
      }
    }

    const typeOrder = ['chemical', 'hybrid', 'physical', 'other'];

    while (target.length < limit) {
      var pickedInRound = false;

      for (final type in typeOrder) {
        if (target.length >= limit) break;
        final bucket = buckets[type]!;
        if (bucket.isEmpty) continue;

        var chosenIndex = bucket.indexWhere((p) {
          final brand = (p['brand_name'] ?? '').toString().trim().toLowerCase();
          return brand.isNotEmpty && !usedBrands.contains(brand);
        });
        if (chosenIndex == -1) {
          chosenIndex = 0;
        }

        final item = bucket.removeAt(chosenIndex);
        final id = (item['product_id'] ?? '').toString();
        final brand = (item['brand_name'] ?? '').toString().trim().toLowerCase();
        if (id.isNotEmpty) usedIds.add(id);
        if (brand.isNotEmpty) usedBrands.add(brand);

        target.add(item);
        pickedInRound = true;
      }

      if (!pickedInRound) break;
    }
  }
}

