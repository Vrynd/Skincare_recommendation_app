import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';

/// Service untuk mengambil katalog sunscreen lengkap beserta klaim bertingkat
/// dan data indeks UV Open-Meteo (real-time pada siang hari, atau otomatis
/// prakiraan puncak siang hari bila dibuka saat malam/dini hari).
class EvaluationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const String _selectWithGradedClaims = '''
    product_id,
    product_code,
    brand_name,
    product_name,
    bpom_number,
    spf,
    spf_is_plus,
    pa_grade,
    pa_is_assumed,
    texture,
    sunscreen_type,
    finish,
    is_water_resistant,
    is_very_water_resistant,
    is_non_comedogenic,
    is_oil_free,
    product_skin_types (
      suitability_level,
      skin_types (skin_type_code, skin_type_name)
    ),
    product_skin_concerns (
      claim_strength,
      skin_concerns (skin_concern_code, skin_concern_name)
    ),
    product_ingredients (
      ingredients (ingredient_code, ingredient_name, category)
    )
  ''';

  static const String _selectFallback = '''
    product_id,
    product_code,
    brand_name,
    product_name,
    bpom_number,
    spf,
    pa_grade,
    texture,
    sunscreen_type,
    finish,
    is_water_resistant,
    is_very_water_resistant,
    is_non_comedogenic,
    is_oil_free,
    product_skin_types (
      skin_types (skin_type_code, skin_type_name)
    ),
    product_skin_concerns (
      skin_concerns (skin_concern_code, skin_concern_name)
    ),
    product_ingredients (
      ingredients (ingredient_code, ingredient_name, category)
    )
  ''';

  /// Mengambil daftar produk sunscreen aktif untuk dievaluasi.
  Future<List<EvaluationProduct>> fetchActiveProducts() async {
    try {
      final List<dynamic> data = await _supabase
          .from('products')
          .select(_selectWithGradedClaims)
          .eq('is_active', true)
          .order('brand_name', ascending: true);

      return data
          .map((row) =>
              EvaluationProduct.fromSupabase(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      debugPrint(
        'EvaluationService graded query fallback triggered: $e',
      );
      try {
        final List<dynamic> fallbackData = await _supabase
            .from('products')
            .select(_selectFallback)
            .eq('is_active', true)
            .order('brand_name', ascending: true);

        return fallbackData
            .map((row) =>
                EvaluationProduct.fromSupabase(Map<String, dynamic>.from(row)))
            .toList();
      } catch (err) {
        debugPrint('EvaluationService fetchActiveProducts error: $err');
        rethrow;
      }
    }
  }

  /// Mengambil nilai UV real-time pada jam 06:00–17:59, atau otomatis mengambil
  /// prakiraan puncak UV siang hari (06:00–17:00) jika malam/dini hari.
  Future<({double uvIndex, String riskLevel, bool isForecast})?>
      fetchUvForEvaluation({
    required double latitude,
    required double longitude,
  }) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&hourly=uv_index'
      '&forecast_days=2'
      '&timezone=auto',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = json.decode(response.body) as Map<String, dynamic>;
      final hourly = data['hourly'] as Map<String, dynamic>?;
      final uvArray = hourly?['uv_index'] as List<dynamic>?;
      if (uvArray == null || uvArray.length < 48) return null;

      final utcOffsetSeconds =
          (data['utc_offset_seconds'] as num?)?.toInt() ?? 0;
      final localTime =
          DateTime.now().toUtc().add(Duration(seconds: utcOffsetSeconds));
      final localHour = localTime.hour.clamp(0, 23);

      double uvIndex;
      bool isForecast;

      if (localHour >= 6 && localHour < 18) {
        uvIndex = (uvArray[localHour] as num?)?.toDouble() ?? 0.0;
        isForecast = false;
      } else {
        isForecast = true;
        // Jika dini hari (00:00–05:59) pakai puncak siang hari ini (index 6..17);
        // jika malam hari (18:00–23:59) pakai puncak siang besok (index 30..41).
        final dayOffset = localHour < 6 ? 0 : 24;
        var maxUv = 0.0;
        for (int h = 6; h <= 17; h++) {
          final val = (uvArray[dayOffset + h] as num?)?.toDouble() ?? 0.0;
          if (val > maxUv) maxUv = val;
        }
        uvIndex = maxUv;
      }

      final risk = switch (UVRiskLevel.fromIndex(uvIndex)) {
        UVRiskLevel.low => 'low',
        UVRiskLevel.moderate => 'moderate',
        UVRiskLevel.high => 'high',
        UVRiskLevel.veryHigh => 'very_high',
        UVRiskLevel.extreme => 'extreme',
      };

      return (uvIndex: uvIndex, riskLevel: risk, isForecast: isForecast);
    } catch (e) {
      debugPrint('EvaluationService fetchUvForEvaluation error: $e');
      return null;
    }
  }
}
