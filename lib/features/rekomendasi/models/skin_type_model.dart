/// Model data untuk menampung jenis kulit (skin_types) dari Supabase.
class SkinTypeModel {
  final String skinTypeId;
  final String skinTypeCode;
  final String skinTypeName;
  final String? description;

  const SkinTypeModel({
    required this.skinTypeId,
    required this.skinTypeCode,
    required this.skinTypeName,
    this.description,
  });

  /// Factory untuk membuat model dari data JSON hasil query Supabase
  factory SkinTypeModel.fromJson(Map<String, dynamic> json) {
    return SkinTypeModel(
      skinTypeId: json['skin_type_id'] as String,
      skinTypeCode: json['skin_type_code'] as String,
      skinTypeName: json['skin_type_name'] as String,
      description: json['description'] as String?,
    );
  }

  /// Map ke JSON untuk penyimpanan jika diperlukan
  Map<String, dynamic> toJson() {
    return {
      'skin_type_id': skinTypeId,
      'skin_type_code': skinTypeCode,
      'skin_type_name': skinTypeName,
      'description': description,
    };
  }

  /// Mendapatkan nama jenis kulit ramah pengguna (default Bahasa Indonesia)
  String get displayName => getDisplay(skinTypeName);

  String localizedName({required bool isEn}) =>
      getDisplay(skinTypeName, isEn: isEn);

  static String getDisplay(String? name, {bool isEn = false}) {
    switch ((name ?? '').toLowerCase()) {
      case 'oily':
        return isEn ? 'Oily Skin' : 'Kulit Berminyak';
      case 'dry':
        return isEn ? 'Dry Skin' : 'Kulit Kering';
      case 'combination':
        return isEn ? 'Combination Skin' : 'Kulit Kombinasi';
      case 'normal':
        return isEn ? 'Normal Skin' : 'Kulit Normal';
      case 'sensitive':
        return isEn ? 'Sensitive Skin' : 'Kulit Sensitif';
      default:
        return name ?? '-';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkinTypeModel && other.skinTypeId == skinTypeId;
  }

  @override
  int get hashCode => skinTypeId.hashCode;
}
