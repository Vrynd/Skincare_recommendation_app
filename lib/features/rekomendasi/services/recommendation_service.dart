import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:recommendation_app/features/rekomendasi/models/recommendation_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/ingredient_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/recommendation_result_model.dart';

/// Service yang mengelola komunikasi data rekomendasi skincare dengan Supabase.
class RecommendationService {
  SupabaseClient get _supabase => Supabase.instance.client;

  /// Mengambil daftar master tipe kulit dari tabel `skin_types`
  Future<List<SkinTypeModel>> fetchSkinTypes() async {
    try {
      final List<dynamic> data = await _supabase
          .from('skin_types')
          .select()
          .order('skin_type_code', ascending: true);

      return data.map((json) => SkinTypeModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('RecommendationService fetchSkinTypes error: $e');
      rethrow;
    }
  }

  /// Mengambil daftar master masalah kulit dari tabel `skin_concerns`
  Future<List<SkinConcernModel>> fetchSkinConcerns() async {
    try {
      final List<dynamic> data = await _supabase
          .from('skin_concerns')
          .select()
          .order('skin_concern_code', ascending: true);

      return data.map((json) => SkinConcernModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('RecommendationService fetchSkinConcerns error: $e');
      rethrow;
    }
  }

  /// Mengambil daftar master bahan kosmetik dari tabel `ingredients`
  Future<List<IngredientModel>> fetchIngredients() async {
    try {
      final List<dynamic> data = await _supabase
          .from('ingredients')
          .select()
          .order('ingredient_name', ascending: true);

      return data.map((json) => IngredientModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('RecommendationService fetchIngredients error: $e');
      rethrow;
    }
  }

  /// Menyimpan formulir rekomendasi baru beserta data dan menghasilkan respon dual-mode
  Future<RecommendationDualModeResponse> submitRecommendations({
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
    try {
      if (mode == 'today' && (latitude == null || longitude == null)) {
        throw Exception(
          'Lokasi tujuan belum ditentukan untuk rekomendasi hari ini. Silakan tentukan lokasi terlebih dahulu.',
        );
      }

      final requestBody = {
        'user_id': userId,
        'skin_type_id': skinTypeId,
        'skin_concern_ids': selectedConcernIds,
        'activity': activity,
        'texture_preference': texturePreference,
        'finish_preference': finishPreference,
        'allergy_status': allergyStatus,
        'avoided_ingredient_ids': avoidedIngredientIds,
        'mode': mode,
        'location_name': locationName,
        'latitude': latitude ?? -6.2,
        'longitude': longitude ?? 106.816,
        'usage_time_preference': usageTime,
      };

      // ── DEBUG LOG: Cetak payload yang dikirim ke edge function ──
      debugPrint('═══════════════════════════════════════════');
      debugPrint('[RecommendationService] REQUEST PAYLOAD:');
      requestBody.forEach((k, v) => debugPrint('  $k: $v'));
      debugPrint('═══════════════════════════════════════════');

      final response = await _supabase.functions.invoke(
        'get_sunscreen_recommendation',
        body: requestBody,
      );

      // ── DEBUG LOG: Cetak response dari edge function ──
      debugPrint('[RecommendationService] RESPONSE STATUS: ${response.status}');
      debugPrint('[RecommendationService] RESPONSE DATA: ${response.data}');
      debugPrint('═══════════════════════════════════════════');

      if (response.status != 200) {
        final errMsg = response.data is Map
            ? (response.data['error'] ?? response.data.toString())
            : response.data.toString();

        if (errMsg.toString().toLowerCase().contains('open-meteo') ||
            errMsg.toString().toLowerCase().contains('indeks uv') ||
            errMsg.toString().toLowerCase().contains('uv')) {
          throw Exception(
            'Layanan indeks UV sedang mengalami gangguan. Tidak dapat melanjutkan rekomendasi hari ini. Silakan coba beberapa saat lagi.',
          );
        }

        throw Exception('HTTP ${response.status}: $errMsg');
      }

      final Map<String, dynamic> responseData =
          Map<String, dynamic>.from(response.data as Map);
      return RecommendationDualModeResponse.fromJson(responseData);
    } catch (e) {
      debugPrint('RecommendationService submitRecommendations error: $e');
      rethrow;
    }
  }

  /// Mengambil daftar riwayat rekomendasi skincare milik user dari tabel Supabase
  Future<List<RecommendationModel>> fetchRecommendations(String userId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('recommendation_results')
          .select('''
            recommendation_result_id,
            recommendation_session_id,
            created_at,
            products!inner (
              product_id,
              product_code,
              product_name,
              brand_name,
              spf,
              pa_grade
            ),
            recommendation_sessions!inner (
              user_id,
              recommendation_code
            )
          ''')
          .eq('recommendation_sessions.user_id', userId)
          .order('created_at', ascending: false);

      final mappedData = data.map((json) {
        final Map<String, dynamic> mutableJson = Map<String, dynamic>.from(json);
        if (mutableJson['products'] != null) {
          final Map<String, dynamic> product = Map<String, dynamic>.from(mutableJson['products']);
          product['category'] = 'sunscreen';
          product['spf_value'] = product['spf']?.toString() ?? '15';
          mutableJson['products'] = product;
        }
        return mutableJson;
      }).toList();

      return mappedData.map((json) => RecommendationModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('RecommendationService fetchRecommendations error: $e');
      rethrow;
    }
  }

  /// Mengambil jumlah rekomendasi produk per kategori skincare milik user
  Future<Map<String, int>> fetchCategoryCounts(String userId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('recommendation_results')
          .select('''
            product_id,
            recommendation_sessions!inner (
              user_id
            )
          ''')
          .eq('recommendation_sessions.user_id', userId);

      // Since the new database and recommendations are exclusively sunscreen
      final counts = {
        'Cleanser': 0,
        'Toner': 0,
        'Serum': 0,
        'Moisture': 0,
        'Sunscreen': data.length,
      };

      return counts;
    } catch (e) {
      debugPrint('RecommendationService fetchCategoryCounts error: $e');
      rethrow;
    }
  }

  /// Mengambil rincian sesi rekomendasi tertentu berdasarkan sessionId
  Future<Map<String, dynamic>?> fetchSessionDetails(String sessionId) async {
    try {
      // 1. Ambil detail sesi utama
      final sessionData = await _supabase
          .from('recommendation_sessions')
          .select('''
            recommendation_session_id,
            recommendation_code,
            activity,
            texture_preference,
            usage_time_preference,
            finish_preference,
            allergy_status,
            location_name,
            latitude,
            longitude,
            uv_index,
            skin_types (
              skin_type_name
            )
          ''')
          .eq('recommendation_session_id', sessionId)
          .single();

      // Calculate UV risk level dynamically for backward compatibility
      double? uvVal = sessionData['uv_index'] != null 
          ? double.tryParse(sessionData['uv_index'].toString()) 
          : null;
      String riskLevel = 'low';
      if (uvVal != null) {
        if (uvVal <= 2) {
          riskLevel = 'low';
        } else if (uvVal <= 5) {
          riskLevel = 'moderate';
        } else if (uvVal <= 7) {
          riskLevel = 'high';
        } else if (uvVal <= 10) {
          riskLevel = 'very_high';
        } else {
          riskLevel = 'extreme';
        }
      }

      // Map usage_time_preference back to usage_time labels for UI compatibility
      String usageTime = 'Pagi & Malam Hari';
      String? pref = sessionData['usage_time_preference'] as String?;
      if (pref == 'morning') {
        usageTime = 'Pagi Hari';
      } else if (pref == 'evening') {
        usageTime = 'Malam Hari';
      }

      final Map<String, dynamic> modifiedSession = Map<String, dynamic>.from(sessionData);
      modifiedSession['usage_time'] = usageTime;
      modifiedSession['uv_risk_level'] = riskLevel;

      // 2. Ambil masalah kulit terpilih
      final List<dynamic> concernsData = await _supabase
          .from('recommendation_concerns')
          .select('skin_concerns (skin_concern_name)')
          .eq('recommendation_session_id', sessionId);
      
      final List<String> concerns = concernsData
          .map((item) {
            final concern = item['skin_concerns'] as Map<String, dynamic>?;
            return concern != null ? concern['skin_concern_name'] as String : '';
          })
          .where((name) => name.isNotEmpty)
          .toList();

      // 3. Ambil bahan kosmetik yang dihindari (alergen)
      final List<dynamic> ingredientsData = await _supabase
          .from('avoided_ingredients')
          .select('ingredients (ingredient_name)')
          .eq('recommendation_session_id', sessionId);

      final List<String> ingredients = ingredientsData
          .map((item) {
            final ingredient = item['ingredients'] as Map<String, dynamic>?;
            return ingredient != null ? ingredient['ingredient_name'] as String : '';
          })
          .where((name) => name.isNotEmpty)
          .toList();

      return {
        'session': modifiedSession,
        'concerns': concerns,
        'ingredients': ingredients,
      };
    } catch (e) {
      debugPrint('RecommendationService fetchSessionDetails error: $e');
      return null;
    }
  }

  /// Mengambil daftar produk hasil rekomendasi untuk sesi tertentu
  Future<List<Map<String, dynamic>>> fetchSessionResults(String sessionId) async {
    try {
      final List<dynamic> data = await _supabase
          .from('recommendation_results')
          .select('''
            recommendation_result_id,
            match_score,
            recommendation_category,
            rank_position,
            skin_type_score,
            activity_score,
            skin_concern_score,
            texture_score,
            finish_score,
            penalty,
            products (
              product_id,
              product_code,
              brand_name,
              product_name,
              spf,
              pa_grade,
              bpom_number
            )
          ''')
          .eq('recommendation_session_id', sessionId)
          .order('rank_position', ascending: true);

      // Map products to include category and spf_value for backward compatibility
      final mappedData = data.map((item) {
        final Map<String, dynamic> mutableItem = Map<String, dynamic>.from(item);
        if (mutableItem['products'] != null) {
          final Map<String, dynamic> product = Map<String, dynamic>.from(mutableItem['products']);
          product['category'] = 'sunscreen';
          product['spf_value'] = product['spf']?.toString() ?? '15';
          mutableItem['products'] = product;
        }
        return mutableItem;
      }).toList();

      return List<Map<String, dynamic>>.from(mappedData);
    } catch (e) {
      debugPrint('RecommendationService fetchSessionResults error: $e');
      return [];
    }
  }

  static const String _productDetailSelect = '''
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

  Map<String, dynamic> _mapProductItem(dynamic item) {
    final Map<String, dynamic> mutableItem = Map<String, dynamic>.from(item);
    mutableItem['category'] = 'sunscreen';
    mutableItem['spf_value'] = mutableItem['spf']?.toString() ?? '15';

    final rawSkinTypes = mutableItem['product_skin_types'];
    final skinTypes = <String>[];
    if (rawSkinTypes is List) {
      for (final row in rawSkinTypes) {
        if (row is Map && row['skin_types'] is Map) {
          final st = row['skin_types'] as Map;
          final code =
              (st['skin_type_code'] ?? st['skin_type_name'] ?? '').toString();
          if (code.isNotEmpty && !skinTypes.contains(code)) {
            skinTypes.add(code);
          }
        }
      }
    }
    mutableItem['skin_types'] = skinTypes;

    final rawConcerns = mutableItem['product_skin_concerns'];
    final skinConcerns = <String>[];
    if (rawConcerns is List) {
      for (final row in rawConcerns) {
        if (row is Map && row['skin_concerns'] is Map) {
          final sc = row['skin_concerns'] as Map;
          final code =
              (sc['skin_concern_code'] ?? sc['skin_concern_name'] ?? '')
                  .toString();
          if (code.isNotEmpty && !skinConcerns.contains(code)) {
            skinConcerns.add(code);
          }
        }
      }
    }
    mutableItem['skin_concerns'] = skinConcerns;

    final rawIngredients = mutableItem['product_ingredients'];
    final ingredients = <Map<String, String>>[];
    final seenCodes = <String>{};
    if (rawIngredients is List) {
      for (final row in rawIngredients) {
        if (row is Map && row['ingredients'] is Map) {
          final ing = row['ingredients'] as Map;
          final code = (ing['ingredient_code'] ?? '').toString().trim();
          final name = (ing['ingredient_name'] ?? code).toString().trim();
          final category = (ing['category'] ?? '').toString().trim();
          final key = code.isNotEmpty ? code : name;
          if (name.isNotEmpty && seenCodes.add(key)) {
            ingredients.add({
              'code': code,
              'name': name,
              'category': category,
            });
          }
        }
      }
    }
    mutableItem['ingredients'] = ingredients;

    return mutableItem;
  }

  /// Mengambil daftar semua produk sunscreen aktif dari database
  Future<List<Map<String, dynamic>>> fetchActiveSunscreens() async {
    try {
      final List<dynamic> data = await _supabase
          .from('products')
          .select(_productDetailSelect)
          .eq('is_active', true)
          .order('product_code', ascending: true);

      return data.map(_mapProductItem).toList();
    } catch (e) {
      debugPrint('RecommendationService fetchActiveSunscreens error: $e');
      return [];
    }
  }

  /// Mengambil detail satu produk sunscreen aktif berdasarkan ID produk
  Future<Map<String, dynamic>?> fetchProductById(String productId) async {
    try {
      final data = await _supabase
          .from('products')
          .select(_productDetailSelect)
          .eq('product_id', productId)
          .maybeSingle();

      if (data == null) return null;
      return _mapProductItem(data);
    } catch (e) {
      debugPrint('RecommendationService fetchProductById error: $e');
      return null;
    }
  }

  /// Menghapus baris hasil rekomendasi tertentu berdasarkan ID hasil rekomendasi
  Future<void> deleteRecommendationResult(String resultId) async {
    try {
      await _supabase
          .from('recommendation_results')
          .delete()
          .eq('recommendation_result_id', resultId);
    } catch (e) {
      debugPrint('RecommendationService deleteRecommendationResult error: $e');
      rethrow;
    }
  }
}
