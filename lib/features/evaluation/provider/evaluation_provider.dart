import 'package:flutter/material.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/services/evaluation_scoring_engine.dart';
import 'package:recommendation_app/features/evaluation/services/evaluation_service.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';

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
  String? _selectedUsageTime;

  // Lokasi & UV (GPS atau kota pilihan khusus)
  bool _isCustomLocation = false;
  String? _customLocationName;
  double? _customLatitude;
  double? _customLongitude;
  double? _customUvIndex;
  String? _customUvRiskLevel;
  bool _isLoadingCustomLocation = false;
  bool _isCustomUvError = false;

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
  String? get selectedUsageTime => _selectedUsageTime;

  bool get isCustomLocation => _isCustomLocation;
  String? get customLocationName => _customLocationName;
  double? get customLatitude => _customLatitude;
  double? get customLongitude => _customLongitude;
  double? get customUvIndex => _customUvIndex;
  String? get customUvRiskLevel => _customUvRiskLevel;
  bool get isLoadingCustomLocation => _isLoadingCustomLocation;
  bool get isCustomUvError => _isCustomUvError;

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

  void setSelectedUsageTime(String? value) {
    _selectedUsageTime = value;
    notifyListeners();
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
        usageTimeCode: mappedUsageTime,
        isNight: isNight,
      );

      if (result != null) {
        _customUvIndex = result.uvIndex;
        _customUvRiskLevel = result.riskLevel;
        _isCustomUvError = false;
      } else {
        _customUvIndex = null;
        _customUvRiskLevel = null;
        _isCustomUvError = true;
      }
    } catch (_) {
      _customUvIndex = null;
      _customUvRiskLevel = null;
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
    _selectedUsageTime = null;
    resetToGpsLocation();
    notifyListeners();
  }

  String get mappedActivity => switch (_selectedActivity) {
        'Di Dalam Ruangan' || 'Dalam Ruangan (Indoor)' => 'indoor',
        'Di Luar Ruangan' || 'Luar Ruangan Ringan' => 'outdoor_light',
        'Luar Ruangan Intens' => 'outdoor_intense',
        'Olahraga' || 'Olahraga / Sport' => 'sport',
        'Berenang' || 'Berenang / Aktivitas Air' => 'swim',
        _ => 'indoor',
      };

  String get mappedTexture => switch (_selectedTexture) {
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

  String get mappedFinish => switch (_selectedFinish) {
        'Matte' => 'matte',
        'Dewy' || 'Dewy / Glowy' => 'dewy',
        'Natural' || 'Natural / Satin' => 'natural',
        'Tone-Up' => 'tone_up',
        _ => 'natural',
      };

  String get mappedUsageTime {
    if (!isNight) return 'realtime';
    return switch (_selectedUsageTime) {
      'Pagi Hari' => 'morning',
      'Siang Hari' => 'afternoon',
      'Malam Hari' => 'evening',
      _ => 'morning',
    };
  }

  bool get isProfileValid {
    if (_selectedSkinType == null ||
        _selectedActivity == null ||
        _selectedTexture == null ||
        _selectedFinish == null) {
      return false;
    }
    if (isNight && _selectedUsageTime == null) {
      return false;
    }
    return true;
  }

  bool get isReadyToEvaluate => _selectedProduct != null && isProfileValid;

  /// Menjalankan evaluasi kecocokan secara langsung dan menyimpan hasilnya di memori.
  Future<EvaluationResult?> runEvaluation(
    HomeLocationProvider locationProvider,
  ) async {
    if (!isReadyToEvaluate) return null;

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
      } else {
        lat = locationProvider.currentPosition?.latitude;
        lon = locationProvider.currentPosition?.longitude;
        locName = locationProvider.readableAddress;
        uvIndex = locationProvider.uvIndex;
        uvRisk = _riskToCode(locationProvider.uvRiskLevel);
      }

      // Jika malam hari atau ingin prakiraan besok, ambil prakiraan UV jendela waktu besok
      if (lat != null && lon != null && isNight) {
        final forecast = await _service.fetchUvForEvaluation(
          latitude: lat,
          longitude: lon,
          usageTimeCode: mappedUsageTime,
          isNight: true,
        );
        if (forecast != null) {
          uvIndex = forecast.uvIndex;
          uvRisk = forecast.riskLevel;
          isForecast = forecast.isForecast;
        }
      }

      final input = EvaluationInput(
        product: _selectedProduct!,
        skinType: _selectedSkinType!,
        skinConcerns: _selectedSkinConcerns,
        activityCode: mappedActivity,
        texturePreferenceCode: mappedTexture,
        finishPreferenceCode: mappedFinish,
        locationName: locName,
        uvIndex: uvIndex,
        uvRiskLevel: uvRisk,
        usageTimeCode: mappedUsageTime,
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
