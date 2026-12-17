import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penyimpanan lokal untuk daftar ID produk sunscreen yang di-bookmark per pengguna.
class BookmarkStorageService {
  static const String _keyPrefix = 'bookmarked_product_ids_';
  static const String _viewModeKey = 'favorites_is_grid_view';

  String _storageKey(String? userId) {
    final normalized = (userId ?? '').trim();
    return '$_keyPrefix${normalized.isEmpty ? 'guest' : normalized}';
  }

  Future<List<String>> getBookmarkedIds(String? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_storageKey(userId));
      return list ?? const [];
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveBookmarkedIds(String? userId, List<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey(userId), ids);
    } catch (_) {
      // Hindari crash jika SharedPreferences tidak tersedia
    }
  }

  Future<bool> getIsGridView() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_viewModeKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> saveIsGridView(bool isGrid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_viewModeKey, isGrid);
    } catch (_) {
      // Hindari crash jika SharedPreferences tidak tersedia
    }
  }
}
