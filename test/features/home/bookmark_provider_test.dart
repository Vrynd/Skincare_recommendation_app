import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/features/home/provider/bookmark_provider.dart';
import 'package:recommendation_app/features/home/services/bookmark_storage_service.dart';

class _InMemoryBookmarkStorage extends BookmarkStorageService {
  final Map<String, List<String>> store = {};
  bool isGrid = true;

  @override
  Future<List<String>> getBookmarkedIds(String? userId) async {
    return List<String>.from(store[userId ?? 'guest'] ?? const []);
  }

  @override
  Future<void> saveBookmarkedIds(String? userId, List<String> ids) async {
    store[userId ?? 'guest'] = List<String>.from(ids);
  }

  @override
  Future<bool> getIsGridView() async => isGrid;

  @override
  Future<void> saveIsGridView(bool value) async {
    isGrid = value;
  }
}

void main() {
  group('BookmarkProvider', () {
    test('toggles, persists per user, and resolves products in newest-first order',
        () async {
      final storage = _InMemoryBookmarkStorage();
      final provider = BookmarkProvider(storageService: storage);

      await provider.syncUser('user-1');
      expect(provider.count, 0);

      final addedFirst = await provider.toggleBookmark('p1');
      expect(addedFirst, isTrue);
      expect(provider.isBookmarked('p1'), isTrue);

      await provider.toggleBookmark('p2');
      expect(provider.bookmarkedIds, ['p2', 'p1']);
      expect(storage.store['user-1'], ['p2', 'p1']);

      final catalog = [
        {'product_id': 'p1', 'product_name': 'Product 1'},
        {'product_id': 'p2', 'product_name': 'Product 2'},
        {'product_id': 'p3', 'product_name': 'Product 3'},
      ];
      final resolved = provider.resolveBookmarkedProducts(catalog);
      expect(resolved.map((e) => e['product_id']), ['p2', 'p1']);

      final removed = await provider.toggleBookmark('p1');
      expect(removed, isFalse);
      expect(provider.bookmarkedIds, ['p2']);
    });

    test('isolates bookmarks per user and clears all cleanly', () async {
      final storage = _InMemoryBookmarkStorage();
      storage.store['user-a'] = ['p1'];
      storage.store['user-b'] = ['p2', 'p3'];

      final provider = BookmarkProvider(storageService: storage);

      await provider.syncUser('user-a');
      expect(provider.bookmarkedIds, ['p1']);

      await provider.syncUser('user-b');
      expect(provider.bookmarkedIds, ['p2', 'p3']);

      await provider.clearAll();
      expect(provider.count, 0);
      expect(storage.store['user-b'], isEmpty);
    });

    test('toggles and persists grid/list view preference', () async {
      final storage = _InMemoryBookmarkStorage()..isGrid = false;
      final provider = BookmarkProvider(storageService: storage);

      await provider.syncUser('user-1');
      expect(provider.isGridView, isFalse);

      await provider.toggleViewMode();
      expect(provider.isGridView, isTrue);
      expect(storage.isGrid, isTrue);
    });
  });
}
