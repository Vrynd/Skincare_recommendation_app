import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recommendation_app/features/skin_profile/models/skin_profile_model.dart';

/// Layanan penyimpanan lokal Profil Kulit per pengguna menggunakan SharedPreferences.
class SkinProfileStorageService {
  static const String _keyPrefix = 'user_skin_profile_v1_';

  String _storageKey(String? userId) {
    final normalized = (userId ?? '').trim();
    return '$_keyPrefix${normalized.isEmpty ? 'guest' : normalized}';
  }

  Future<SkinProfileModel?> loadProfile(String? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey(userId));
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return SkinProfileModel.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(String? userId, SkinProfileModel profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey(userId), jsonEncode(profile.toJson()));
    } catch (_) {
      // Hindari crash jika SharedPreferences gagal menulis
    }
  }

  Future<void> clearProfile(String? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey(userId));
    } catch (_) {
      // Hindari crash jika SharedPreferences gagal menghapus
    }
  }
}
