import 'package:flutter_test/flutter_test.dart';
import 'package:recommendation_app/features/history/models/history_filter.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';

void main() {
  final referenceNow = DateTime(2026, 12, 18, 12, 0);

  HistoryItem makeItem({
    required String id,
    required DateTime createdAt,
    String brandName = 'SOMETHINC',
    String productName = 'Holyshield UV Watery Gel',
    double matchScore = 90,
    String sunscreenType = 'chemical',
  }) {
    return HistoryItem(
      resultId: 'res-$id',
      sessionId: 'sess-$id',
      recommendationCode: 'REC-$id',
      matchScore: matchScore,
      recommendationCategory: 'highly_recommended',
      rankPosition: 1,
      createdAt: createdAt,
      productId: 'prod-$id',
      productCode: 'CODE-$id',
      brandName: brandName,
      productName: productName,
      spf: 50,
      paGrade: 'PA++++',
      sunscreenType: sunscreenType,
      texture: 'gel',
      finish: 'natural',
    );
  }

  final items = [
    makeItem(
      id: '1',
      createdAt: DateTime(2026, 12, 18, 9, 0),
      brandName: 'SOMETHINC',
      productName: 'Holyshield UV Watery Gel',
      matchScore: 85,
      sunscreenType: 'chemical',
    ),
    makeItem(
      id: '2',
      createdAt: DateTime(2026, 12, 15, 14, 0),
      brandName: 'AZARINE',
      productName: 'Calm My Acne Sunscreen',
      matchScore: 94,
      sunscreenType: 'hybrid',
    ),
    makeItem(
      id: '3',
      createdAt: DateTime(2026, 11, 10, 11, 0),
      brandName: 'WARDAH',
      productName: 'UV Shield Aqua Fresh',
      matchScore: 76,
      sunscreenType: 'physical',
    ),
  ];

  group('HistoryFilter', () {
    test('returns items sorted newest-first by default', () {
      const filter = HistoryFilter();
      expect(filter.hasActiveFilters, isFalse);
      expect(filter.activeFilterCount, 0);

      final result = filter.apply(items, now: referenceNow);
      expect(result.map((e) => e.sessionId), ['sess-1', 'sess-2', 'sess-3']);
    });

    test('filters by period (today / last7Days / last30Days)', () {
      final todayRes = const HistoryFilter(
        period: HistoryPeriodFilter.today,
      ).apply(items, now: referenceNow);
      expect(todayRes.map((e) => e.sessionId), ['sess-1']);

      final weekRes = const HistoryFilter(
        period: HistoryPeriodFilter.last7Days,
      ).apply(items, now: referenceNow);
      expect(weekRes.map((e) => e.sessionId), ['sess-1', 'sess-2']);

      final monthRes = const HistoryFilter(
        period: HistoryPeriodFilter.last30Days,
      ).apply(items, now: referenceNow);
      expect(monthRes.map((e) => e.sessionId), ['sess-1', 'sess-2']);
    });

    test('filters by search query, minimum score, and sunscreen type', () {
      const filter = HistoryFilter(
        minMatchScore: 80,
        sunscreenType: 'hybrid',
      );
      expect(filter.activeFilterCount, 2);

      final result = filter.apply(
        items,
        searchQuery: 'azarine',
        now: referenceNow,
      );
      expect(result.map((e) => e.sessionId), ['sess-2']);
    });

    test('sorts by oldest and highestScore, and clears cleanly', () {
      const oldestFilter = HistoryFilter(sortBy: HistorySortOption.oldest);
      expect(
        oldestFilter.apply(items, now: referenceNow).map((e) => e.sessionId),
        ['sess-3', 'sess-2', 'sess-1'],
      );

      const scoreFilter = HistoryFilter(
        sortBy: HistorySortOption.highestScore,
        minMatchScore: 80,
      );
      expect(scoreFilter.activeFilterCount, 2);
      expect(
        scoreFilter.apply(items, now: referenceNow).map((e) => e.sessionId),
        ['sess-2', 'sess-1'],
      );

      final cleared = scoreFilter.clear();
      expect(cleared.hasActiveFilters, isFalse);
      expect(cleared.activeFilterCount, 0);
    });
  });
}
