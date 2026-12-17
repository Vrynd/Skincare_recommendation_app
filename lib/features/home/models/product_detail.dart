import 'package:flutter/material.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/features/home/models/product_filter.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';

class ProductIngredientItem {
  final String code;
  final String name;
  final String category;

  const ProductIngredientItem({
    required this.code,
    required this.name,
    required this.category,
  });

  bool get isSensitiveNotice {
    final normalizedCode = code.trim().toLowerCase();
    final normalizedCategory = category.trim().toLowerCase();
    const sensitiveCodes = {
      'fragrance',
      'alcohol',
      'alcohol_denat',
      'methylparaben',
      'paraben',
      'dmdm_hydantoin',
      'oxybenzone',
      'benzophenone_3',
    };
    return sensitiveCodes.contains(normalizedCode) ||
        normalizedCategory == 'allergen' ||
        normalizedCategory == 'irritant';
  }
}

class ProductDetailModel {
  final String productId;
  final String productCode;
  final String brandName;
  final String productName;
  final String bpomNumber;
  final String? imageUrl;
  final int spf;
  final String paGrade;
  final String sunscreenType;
  final String texture;
  final String finish;
  final bool isWaterResistant;
  final bool isVeryWaterResistant;
  final bool isNonComedogenic;
  final bool isOilFree;
  final List<String> skinTypes;
  final List<String> skinConcerns;
  final List<ProductIngredientItem> ingredients;

  const ProductDetailModel({
    required this.productId,
    required this.productCode,
    required this.brandName,
    required this.productName,
    required this.bpomNumber,
    this.imageUrl,
    required this.spf,
    required this.paGrade,
    required this.sunscreenType,
    required this.texture,
    required this.finish,
    required this.isWaterResistant,
    required this.isVeryWaterResistant,
    required this.isNonComedogenic,
    required this.isOilFree,
    required this.skinTypes,
    required this.skinConcerns,
    this.ingredients = const [],
  });

  factory ProductDetailModel.fromMap(Map<String, dynamic> map) {
    return ProductDetailModel(
      productId: (map['product_id'] ?? '').toString(),
      productCode: (map['product_code'] ?? '').toString(),
      brandName: (map['brand_name'] ?? '-').toString(),
      productName: (map['product_name'] ?? '-').toString(),
      bpomNumber: _nonEmptyOrDash(map['bpom_number']),
      imageUrl: map['image_url'] as String?,
      spf: (map['spf'] as num?)?.toInt() ?? 30,
      paGrade: _nonEmptyOrDash(map['pa_grade']),
      sunscreenType: (map['sunscreen_type'] ?? '').toString(),
      texture: (map['texture'] ?? '').toString(),
      finish: (map['finish'] ?? '').toString(),
      isWaterResistant: map['is_water_resistant'] == true,
      isVeryWaterResistant: map['is_very_water_resistant'] == true,
      isNonComedogenic: map['is_non_comedogenic'] == true,
      isOilFree: map['is_oil_free'] == true,
      skinTypes: _extractSkinTypes(map),
      skinConcerns: _extractSkinConcerns(map),
      ingredients: _extractIngredients(map),
    );
  }

  static String _nonEmptyOrDash(dynamic value) {
    final str = value?.toString().trim() ?? '';
    return str.isEmpty ? '-' : str;
  }

  static List<String> _extractSkinTypes(Map<String, dynamic> map) {
    final direct = map['skin_types'];
    if (direct is List) {
      return direct
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final nested = map['product_skin_types'];
    if (nested is List) {
      final result = <String>[];
      for (final item in nested) {
        if (item is Map) {
          final st = item['skin_types'];
          if (st is Map) {
            final label = (st['skin_type_code'] ?? st['skin_type_name'] ?? '')
                .toString()
                .trim();
            if (label.isNotEmpty && !result.contains(label)) {
              result.add(label);
            }
          }
        }
      }
      return result;
    }

    return const [];
  }

  static List<String> _extractSkinConcerns(Map<String, dynamic> map) {
    final direct = map['skin_concerns'];
    if (direct is List) {
      return direct
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final nested = map['product_skin_concerns'];
    if (nested is List) {
      final result = <String>[];
      for (final item in nested) {
        if (item is Map) {
          final sc = item['skin_concerns'];
          if (sc is Map) {
            final label =
                (sc['skin_concern_code'] ?? sc['skin_concern_name'] ?? '')
                    .toString()
                    .trim();
            if (label.isNotEmpty && !result.contains(label)) {
              result.add(label);
            }
          }
        }
      }
      return result;
    }

    return const [];
  }

  static List<ProductIngredientItem> _extractIngredients(
    Map<String, dynamic> map,
  ) {
    final result = <ProductIngredientItem>[];
    final seen = <String>{};

    void addItem(String code, String name, String category) {
      final cleanName = name.trim();
      final cleanCode = code.trim();
      final key = cleanCode.isNotEmpty ? cleanCode : cleanName;
      if (cleanName.isNotEmpty && seen.add(key)) {
        result.add(
          ProductIngredientItem(
            code: cleanCode,
            name: cleanName,
            category: category.trim(),
          ),
        );
      }
    }

    final direct = map['ingredients'];
    if (direct is List) {
      for (final item in direct) {
        if (item is Map) {
          addItem(
            (item['code'] ?? item['ingredient_code'] ?? '').toString(),
            (item['name'] ?? item['ingredient_name'] ?? '').toString(),
            (item['category'] ?? '').toString(),
          );
        }
      }
      return result;
    }

    final nested = map['product_ingredients'];
    if (nested is List) {
      for (final item in nested) {
        if (item is Map && item['ingredients'] is Map) {
          final ing = item['ingredients'] as Map;
          addItem(
            (ing['ingredient_code'] ?? '').toString(),
            (ing['ingredient_name'] ?? '').toString(),
            (ing['category'] ?? '').toString(),
          );
        }
      }
    }

    return result;
  }

  List<ProductIngredientItem> get activeIngredients => ingredients
      .where((e) => e.category.toLowerCase() == 'active')
      .toList();

  List<ProductIngredientItem> get uvFilterIngredients => ingredients
      .where((e) => e.category.toLowerCase() == 'uv_filter')
      .toList();

  List<ProductIngredientItem> get otherIngredients => ingredients
      .where((e) {
        final cat = e.category.toLowerCase();
        return cat != 'active' && cat != 'uv_filter';
      })
      .toList();

  String get sunscreenTypeLabel {
    switch (sunscreenType.trim().toLowerCase()) {
      case 'chemical':
        return 'Chemical';
      case 'physical':
        return 'Physical';
      case 'hybrid':
        return 'Hybrid';
      default:
        return sunscreenType.trim().isEmpty ? '-' : sunscreenType;
    }
  }

  String get textureLabel => texture.trim().isEmpty
      ? '-'
      : ProductFilter.formatTextureLabel(texture);

  String get finishLabel =>
      finish.trim().isEmpty ? '-' : ProductFilter.formatFinishLabel(finish);

  List<String> get displaySkinTypes =>
      skinTypes.map((e) => SkinTypeModel.getDisplay(e)).toList();

  List<String> get displaySkinConcerns =>
      skinConcerns.map((e) => SkinConcernModel.getDisplay(e)).toList();

  List<String> localizedSkinTypes({required bool isEn}) =>
      skinTypes.map((e) => SkinTypeModel.getDisplay(e, isEn: isEn)).toList();

  List<String> localizedSkinConcerns({required bool isEn}) =>
      skinConcerns.map((e) => SkinConcernModel.getDisplay(e, isEn: isEn)).toList();

  Color get brandColor {
    const accents = [
      AppColors.accentPurple,
      AppColors.accentOrange,
      AppColors.accentPink,
      AppColors.accentIndigo,
      AppColors.accentBlue,
      AppColors.accentTeal,
      AppColors.accentAmber,
      AppColors.accentRed,
      AppColors.accentLavender,
      AppColors.accentSage,
      AppColors.accentCyan,
    ];
    int hash = 5381;
    for (final c in brandName.toLowerCase().codeUnits) {
      hash = ((hash << 5) + hash + c) & 0x7FFFFFFF;
    }
    return accents[hash % accents.length];
  }
}
