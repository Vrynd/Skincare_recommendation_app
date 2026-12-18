import 'package:flutter/material.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/services/evaluation_scoring_engine.dart';
import 'package:recommendation_app/features/evaluation/services/evaluation_service.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/skin_profile/models/skin_profile_model.dart';

/// Provider yang mengelola alur tunggal Evaluasi Kecocokan Produk Sunscreen.
class EvaluationProvider extends ChangeNotifier {
  final EvaluationService _service = EvaluationService();

  // Katalog produk aktif dengan klaim bertingkat
  List<EvaluationProduct> _products = [];
  bool _isLoadingProducts = false;
  String? _productsError;

  // Pilihan form evaluasi
  EvaluationProduct? _selectedProduct;
  SkinTypeModel? _selectedSkinType;
  List<SkinConcernModel> _selectedSkinConcerns = [];
  String? _selectedActivity;
  String? _selectedTexture;
  String? _selectedFinish;

  // Lokasi & UV (GPS atau kota pilihan khusus)
  bool _isCustomLocation = false;
  String? _customLocationName;
  double? _customLatitude;
  double? _customLongitude;
  double? _customUvIndex;
  String? _customUvRiskLevel;
  bool _customIsForecast = false;
  bool _isLoadingCustomLocation = false;
  bool _isCustomUvError = false;

  // Cache prakiraan puncak UV siang hari untuk lokasi GPS saat malam/dini hari
  double? _gpsForecastUvIndex;
  String? _gpsForecastRiskLevel;
  double? _gpsForecastLat;
  double? _gpsForecastLon;
  bool _isLoadingGpsForecast = false;

  // Hasil evaluasi
  EvaluationResult? _latestResult;
  bool _isEvaluating = false;

  // Getters
  List<EvaluationProduct> get products => _products;
  bool get isLoadingProducts => _isLoadingProducts;
  String? get productsError => _productsError;

  EvaluationProduct? get selectedProduct => _selectedProduct;
  SkinTypeModel? get selectedSkinType => _selectedSkinType;
  List<SkinConcernModel> get selectedSkinConcerns => _selectedSkinConcerns;
  String? get selectedActivity => _selectedActivity;
  String? get selectedTexture => _selectedTexture;
  String? get selectedFinish => _selectedFinish;

  bool get isCustomLocation => _isCustomLocation;
  String? get customLocationName => _customLocationName;
  double? get customLatitude => _customLatitude;
  double? get customLongitude => _customLongitude;
  double? get customUvIndex => _customUvIndex;
  String? get customUvRiskLevel => _customUvRiskLevel;
  bool get customIsForecast => _customIsForecast;
  bool get isLoadingCustomLocation => _isLoadingCustomLocation;
  bool get isCustomUvError => _isCustomUvError;
  bool get isLoadingGpsForecast => _isLoadingGpsForecast;

  EvaluationResult? get latestResult => _latestResult;
  bool get isEvaluating => _isEvaluating;

  bool get isNight {
    final hour = DateTime.now().hour;
    return hour >= 18 || hour < 6;
  }

  /// Memuat katalog produk aktif (dengan cache memori).
  Future<void> loadProducts({bool force = false}) async {
    if (!force && _products.isNotEmpty) return;

    _isLoadingProducts = true;
    _productsError = null;
    notifyListeners();

    try {
      _products = await _service.fetchActiveProducts();
    } catch (e) {
      _productsError = e.toString();
      debugPrint('EvaluationProvider loadProducts error: $e');
    } finally {
      _isLoadingProducts = false;
      notifyListeners();
    }
  }

  void setSelectedProduct(EvaluationProduct? product) {
    _selectedProduct = product;
    notifyListeners();
  }

  void setSelectedSkinType(SkinTypeModel? value) {
    _selectedSkinType = value;
    notifyListeners();
  }

  void setSelectedSkinConcerns(List<SkinConcernModel> values) {
    if (values.length <= 2) {
      _selectedSkinConcerns = values;
      notifyListeners();
    }
  }

  void setSelectedActivity(String? value) {
    _selectedActivity = value;
    notifyListeners();
  }

  void setSelectedTexture(String? value) {
    _selectedTexture = value;
    notifyListeners();
  }

  void setSelectedFinish(String? value) {
    _selectedFinish = value;
    notifyListeners();
  }

  /// Menyiapkan prakiraan puncak UV siang hari untuk koordinat GPS saat malam/dini hari.
  Future<void> syncGpsDaytimePeakUv(HomeLocationProvider locationProvider) async {
    if (!isNight || _isCustomLocation) return;
    final pos = locationProvider.currentPosition;
    if (pos == null) return;

    final sameCoords = _gpsForecastLat == pos.latitude &&
        _gpsForecastLon == pos.longitude &&
        _gpsForecastUvIndex != null;
    if (sameCoords || _isLoadingGpsForecast) return;

    _isLoadingGpsForecast = true;
    notifyListeners();

    try {
      final result = await _service.fetchUvForEvaluation(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      if (result != null) {
        _gpsForecastUvIndex = result.uvIndex;
        _gpsForecastRiskLevel = result.riskLevel;
        _gpsForecastLat = pos.latitude;
        _gpsForecastLon = pos.longitude;
      }
    } finally {
      _isLoadingGpsForecast = false;
      notifyListeners();
    }
  }

  /// Mengembalikan UV efektif yang dipakai baik di kartu pratinjau maupun saat evaluasi.
  ({
    double? uvIndex,
    UVRiskLevel? riskLevel,
    bool isForecast,
    bool isLoading,
    bool isError,
  }) resolveDisplayUv(HomeLocationProvider locationProvider) {
    if (_isCustomLocation) {
      final uv = _customUvIndex;
      return (
        uvIndex: uv,
        riskLevel: (uv != null && !_isCustomUvError)
            ? UVRiskLevel.fromIndex(uv)
            : null,
        isForecast: _customIsForecast,
        isLoading: _isLoadingCustomLocation,
        isError: _isCustomUvError,
      );
    }

    if (locationProvider.isUvError) {
      return (
        uvIndex: null,
        riskLevel: null,
        isForecast: false,
        isLoading: false,
        isError: true,
      );
    }

    if (!isNight) {
      final uv = locationProvider.uvIndex;
      return (
        uvIndex: uv,
        riskLevel: UVRiskLevel.fromIndex(uv),
        isForecast: false,
        isLoading: locationProvider.isUvLoading,
        isError: false,
      );
    }

    // Malam / dini hari: prioritaskan prakiraan puncak siang dari API
    if (_gpsForecastUvIndex != null) {
      final uv = _gpsForecastUvIndex!;
      return (
        uvIndex: uv,
        riskLevel: UVRiskLevel.fromIndex(uv),
        isForecast: true,
        isLoading: _isLoadingGpsForecast,
        isError: false,
      );
    }

    // Fallback cepat saat dini hari (00:00–05:59) dari hourlyForecast hari ini
    if (DateTime.now().hour < 6 && locationProvider.hourlyForecast.isNotEmpty) {
      var peak = 0.0;
      for (final f in locationProvider.hourlyForecast) {
        if (f.uvIndex > peak) peak = f.uvIndex;
      }
      return (
        uvIndex: peak,
        riskLevel: UVRiskLevel.fromIndex(peak),
        isForecast: true,
        isLoading: _isLoadingGpsForecast,
        isError: false,
      );
    }

    final uv = locationProvider.uvIndex;
    return (
      uvIndex: uv,
      riskLevel: UVRiskLevel.fromIndex(uv),
      isForecast: false,
      isLoading: _isLoadingGpsForecast,
      isError: false,
    );
  }

  Future<void> setCustomLocation({
    required String name,
    required double latitude,
    required double longitude,
  }) async {
    _isCustomLocation = true;
    _customLocationName = name;
    _customLatitude = latitude;
    _customLongitude = longitude;
    _isLoadingCustomLocation = true;
    _isCustomUvError = false;
    notifyListeners();

    try {
      final result = await _service.fetchUvForEvaluation(
        latitude: latitude,
        longitude: longitude,
      );

      if (result != null) {
        _customUvIndex = result.uvIndex;
        _customUvRiskLevel = result.riskLevel;
        _customIsForecast = result.isForecast;
        _isCustomUvError = false;
      } else {
        _customUvIndex = null;
        _customUvRiskLevel = null;
        _customIsForecast = false;
        _isCustomUvError = true;
      }
    } catch (_) {
      _customUvIndex = null;
      _customUvRiskLevel = null;
      _customIsForecast = false;
      _isCustomUvError = true;
    } finally {
      _isLoadingCustomLocation = false;
      notifyListeners();
    }
  }

  void resetToGpsLocation() {
    _isCustomLocation = false;
    _isCustomUvError = false;
    _customLocationName = null;
    _customLatitude = null;
    _customLongitude = null;
    _customUvIndex = null;
    _customUvRiskLevel = null;
    _customIsForecast = false;
    _isLoadingCustomLocation = false;
    notifyListeners();
  }

  void resetForm() {
    _selectedProduct = null;
    _selectedSkinType = null;
    _selectedSkinConcerns = [];
    _selectedActivity = null;
    _selectedTexture = null;
    _selectedFinish = null;
    resetToGpsLocation();
    notifyListeners();
  }

  static String mapActivityCode(String? raw) => switch (raw) {
        'Di Dalam Ruangan' || 'Dalam Ruangan (Indoor)' => 'indoor',
        'Di Luar Ruangan' || 'Luar Ruangan Ringan' => 'outdoor_light',
        'Luar Ruangan Intens' => 'outdoor_intense',
        'Olahraga' || 'Olahraga / Sport' => 'sport',
        'Berenang' || 'Berenang / Aktivitas Air' => 'swim',
        _ => 'indoor',
      };

  static String mapTextureCode(String? raw) => switch (raw) {
        'Gel' => 'gel',
        'Cream' => 'cream',
        'Lotion' => 'lotion',
        'Serum' => 'serum',
        'Milk' => 'milk',
        'Watery' => 'watery',
        'Stick' => 'stick',
        'Spray' => 'spray',
        'Mist' => 'mist',
        _ => 'gel',
      };

  static String mapFinishCode(String? raw) => switch (raw) {
        'Matte' => 'matte',
        'Dewy' || 'Dewy / Glowy' => 'dewy',
        'Natural' || 'Natural / Satin' => 'natural',
        'Tone-Up' => 'tone_up',
        _ => 'natural',
      };

  String get mappedActivity => mapActivityCode(_selectedActivity);

  String get mappedTexture => mapTextureCode(_selectedTexture);

  String get mappedFinish => mapFinishCode(_selectedFinish);

  bool get isProfileValid {
    return _selectedSkinType != null &&
        _selectedActivity != null &&
        _selectedTexture != null &&
        _selectedFinish != null;
  }

  bool get isReadyToEvaluate => _selectedProduct != null && isProfileValid;

  /// Menghitung hasil evaluasi secara langsung & sinkron untuk kartu ringkas live.
  /// Mengembalikan null jika produk/profil belum lengkap atau UV sedang error.
  EvaluationResult? computeLiveEvaluation({
    required HomeLocationProvider locationProvider,
    required SkinProfileModel? skinProfile,
  }) {
    final product = _selectedProduct;
    final effectiveSkinType = skinProfile?.skinType ?? _selectedSkinType;
    if (product == null || effectiveSkinType == null) return null;

    final resolved = resolveDisplayUv(locationProvider);
    if (resolved.isError || resolved.uvIndex == null) return null;

    final uvIndex = resolved.uvIndex!;
    final uvRisk = _riskToCode(
      resolved.riskLevel ?? UVRiskLevel.fromIndex(uvIndex),
    );

    final effectiveConcerns =
        skinProfile?.skinConcerns ?? _selectedSkinConcerns;
    final effectiveActivity = _selectedActivity ?? skinProfile?.activity;
    final effectiveTexture =
        skinProfile?.texturePreference ?? _selectedTexture;
    final effectiveFinish = skinProfile?.finishPreference ?? _selectedFinish;

    final input = EvaluationInput(
      product: product,
      skinType: effectiveSkinType,
      skinConcerns: effectiveConcerns,
      activityCode: mapActivityCode(effectiveActivity),
      texturePreferenceCode: mapTextureCode(effectiveTexture),
      finishPreferenceCode: mapFinishCode(effectiveFinish),
      locationName: _isCustomLocation
          ? (_customLocationName ?? 'Indonesia')
          : locationProvider.readableAddress,
      uvIndex: uvIndex,
      uvRiskLevel: uvRisk,
      usageTimeCode: resolved.isForecast ? 'daytime_peak' : 'realtime',
      isForecastUv: resolved.isForecast,
    );

    final result = EvaluationScoringEngine.evaluate(
      input: input,
      catalog: _products,
    );
    _latestResult = result;
    return result;
  }

  /// Menjalankan evaluasi kecocokan secara langsung dan menyimpan hasilnya di memori.
  Future<EvaluationResult?> runEvaluation(
    HomeLocationProvider locationProvider, {
    SkinProfileModel? skinProfile,
  }) async {
    final effectiveSkinType = skinProfile?.skinType ?? _selectedSkinType;
    if (_selectedProduct == null || effectiveSkinType == null) return null;

    final effectiveConcerns =
        skinProfile?.skinConcerns ?? _selectedSkinConcerns;
    final effectiveActivity = _selectedActivity ?? skinProfile?.activity;
    final effectiveTexture =
        skinProfile?.texturePreference ?? _selectedTexture;
    final effectiveFinish = skinProfile?.finishPreference ?? _selectedFinish;

    _isEvaluating = true;
    notifyListeners();

    try {
      // Pastikan katalog termuat agar alternatif pembanding tetap tersedia
      if (_products.isEmpty) {
        await loadProducts();
      }

      double? lat;
      double? lon;
      String locName;
      double uvIndex;
      String uvRisk;
      bool isForecast = false;

      if (_isCustomLocation &&
          _customLatitude != null &&
          _customLongitude != null) {
        lat = _customLatitude;
        lon = _customLongitude;
        locName = _customLocationName ?? 'Indonesia';
        uvIndex = _customUvIndex ?? locationProvider.uvIndex;
        uvRisk = _customUvRiskLevel ?? _riskToCode(locationProvider.uvRiskLevel);
        isForecast = _customIsForecast;
      } else {
        lat = locationProvider.currentPosition?.latitude;
        lon = locationProvider.currentPosition?.longitude;
        locName = locationProvider.readableAddress;

        if (isNight && lat != null && lon != null) {
          if (_gpsForecastUvIndex != null &&
              _gpsForecastLat == lat &&
              _gpsForecastLon == lon) {
            uvIndex = _gpsForecastUvIndex!;
            uvRisk = _gpsForecastRiskLevel ??
                _riskToCode(UVRiskLevel.fromIndex(uvIndex));
            isForecast = true;
          } else {
            final forecast = await _service.fetchUvForEvaluation(
              latitude: lat,
              longitude: lon,
            );
            if (forecast != null) {
              _gpsForecastUvIndex = forecast.uvIndex;
              _gpsForecastRiskLevel = forecast.riskLevel;
              _gpsForecastLat = lat;
              _gpsForecastLon = lon;
              uvIndex = forecast.uvIndex;
              uvRisk = forecast.riskLevel;
              isForecast = forecast.isForecast;
            } else {
              final resolved = resolveDisplayUv(locationProvider);
              uvIndex = resolved.uvIndex ?? locationProvider.uvIndex;
              uvRisk = _riskToCode(UVRiskLevel.fromIndex(uvIndex));
              isForecast = resolved.isForecast;
            }
          }
        } else {
          uvIndex = locationProvider.uvIndex;
          uvRisk = _riskToCode(locationProvider.uvRiskLevel);
        }
      }

      final input = EvaluationInput(
        product: _selectedProduct!,
        skinType: effectiveSkinType,
        skinConcerns: effectiveConcerns,
        activityCode: mapActivityCode(effectiveActivity),
        texturePreferenceCode: mapTextureCode(effectiveTexture),
        finishPreferenceCode: mapFinishCode(effectiveFinish),
        locationName: locName,
        uvIndex: uvIndex,
        uvRiskLevel: uvRisk,
        usageTimeCode: isForecast ? 'daytime_peak' : 'realtime',
        isForecastUv: isForecast,
      );

      final result = EvaluationScoringEngine.evaluate(
        input: input,
        catalog: _products,
      );
      _latestResult = result;
      return result;
    } catch (e) {
      debugPrint('EvaluationProvider runEvaluation error: $e');
      return null;
    } finally {
      _isEvaluating = false;
      notifyListeners();
    }
  }

  static String _riskToCode(UVRiskLevel level) {
    return switch (level) {
      UVRiskLevel.low => 'low',
      UVRiskLevel.moderate => 'moderate',
      UVRiskLevel.high => 'high',
      UVRiskLevel.veryHigh => 'very_high',
      UVRiskLevel.extreme => 'extreme',
    };
  }
}
