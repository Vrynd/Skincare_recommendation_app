import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';

/// Model data Profil Kulit pengguna yang disimpan untuk dipakai ulang
/// pada fitur Rekomendasi maupun Evaluasi Kecocokan Produk.
class SkinProfileModel {
  final SkinTypeModel skinType;
  final List<SkinConcernModel> skinConcerns;
  final String activity;
  final String texturePreference;
  final String finishPreference;
  final DateTime updatedAt;

  const SkinProfileModel({
    required this.skinType,
    required this.skinConcerns,
    required this.activity,
    required this.texturePreference,
    required this.finishPreference,
    required this.updatedAt,
  });

  List<SkinConcernModel> get activeConcerns =>
      skinConcerns.where((c) => c.skinConcernId != 'none').toList();

  Map<String, dynamic> toJson() {
    return {
      'skin_type': skinType.toJson(),
      'skin_concerns': skinConcerns.map((c) => c.toJson()).toList(),
      'activity': activity,
      'texture_preference': texturePreference,
      'finish_preference': finishPreference,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory SkinProfileModel.fromJson(Map<String, dynamic> json) {
    final rawType = Map<String, dynamic>.from(json['skin_type'] as Map);
    final rawConcerns = json['skin_concerns'] as List<dynamic>? ?? const [];

    return SkinProfileModel(
      skinType: SkinTypeModel.fromJson(rawType),
      skinConcerns: rawConcerns
          .map((item) =>
              SkinConcernModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      activity: (json['activity'] ?? 'Di Dalam Ruangan').toString(),
      texturePreference: (json['texture_preference'] ?? 'Gel').toString(),
      finishPreference: (json['finish_preference'] ?? 'Natural').toString(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
