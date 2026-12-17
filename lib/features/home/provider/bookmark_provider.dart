import 'package:flutter/material.dart';
import 'package:recommendation_app/features/home/services/bookmark_storage_service.dart';

/// Provider yang mengelola daftar produk sunscreen yang disimpan (bookmark) pengguna.
class BookmarkProvider extends ChangeNotifier {
  final BookmarkStorageService _storageService;

  BookmarkProvider({BookmarkStorageService? storageService})
      : _storageService = storageService ?? BookmarkStorageService();

  final List<String> _bookmarkedIds = [];
  String? _activeUserId;
  bool _isLoaded = false;
  bool _isGridView = true;

  List<String> get bookmarkedIds => List.unmodifiable(_bookmarkedIds);
  int get count => _bookmarkedIds.length;
  bool get isLoaded => _isLoaded;
  bool get isGridView => _isGridView;

  bool isBookmarked(String productId) {
    if (productId.isEmpty) return false;
    return _bookmarkedIds.contains(productId);
  }

  /// Menyelaraskan daftar bookmark saat pengguna berganti (login / logout / startup).
  Future<void> syncUser(String? userId) async {
    final normalized = (userId ?? '').trim();
    final targetUser = normalized.isEmpty ? null : normalized;

    if (_isLoaded && _activeUserId == targetUser) return;

    _activeUserId = targetUser;
    final results = await Future.wait([
      _storageService.getBookmarkedIds(targetUser),
      _storageService.getIsGridView(),
    ]);
    final stored = results[0] as List<String>;
    _isGridView = results[1] as bool;
    _bookmarkedIds
      ..clear()
      ..addAll(stored.where((id) => id.trim().isNotEmpty));
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleViewMode() async {
    _isGridView = !_isGridView;
    notifyListeners();
    await _storageService.saveIsGridView(_isGridView);
  }

  /// Menambah atau menghapus produk dari daftar bookmark.
  /// Mengembalikan `true` jika produk kini berada di daftar bookmark.
  Future<bool> toggleBookmark(String productId) async {
    final cleanId = productId.trim();
    if (cleanId.isEmpty) return false;

    final bool nowBookmarked;
    if (_bookmarkedIds.contains(cleanId)) {
      _bookmarkedIds.remove(cleanId);
      nowBookmarked = false;
    } else {
      // Simpan di posisi terdepan agar produk yang baru disimpan tampil lebih dulu
      _bookmarkedIds.insert(0, cleanId);
      nowBookmarked = true;
    }

    notifyListeners();
    await _storageService.saveBookmarkedIds(_activeUserId, _bookmarkedIds);
    return nowBookmarked;
  }

  Future<void> clearAll() async {
    if (_bookmarkedIds.isEmpty) return;
    _bookmarkedIds.clear();
    notifyListeners();
    await _storageService.saveBookmarkedIds(_activeUserId, _bookmarkedIds);
  }

  /// Memetakan ID bookmark menjadi daftar produk lengkap sesuai urutan simpan terbaru.
  List<Map<String, dynamic>> resolveBookmarkedProducts(
    List<Map<String, dynamic>> allProducts,
  ) {
    if (_bookmarkedIds.isEmpty || allProducts.isEmpty) return const [];

    final byId = <String, Map<String, dynamic>>{};
    for (final product in allProducts) {
      final id = (product['product_id'] ?? '').toString();
      if (id.isNotEmpty) {
        byId[id] = product;
      }
    }

    final resolved = <Map<String, dynamic>>[];
    for (final id in _bookmarkedIds) {
      final match = byId[id];
      if (match != null) {
        resolved.add(match);
      }
    }
    return resolved;
  }
}
