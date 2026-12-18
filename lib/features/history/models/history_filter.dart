import 'package:recommendation_app/features/history/models/history_item.dart';

enum HistoryPeriodFilter {
  all,
  today,
  last7Days,
  last30Days,
}

enum HistorySortOption {
  newest,
  oldest,
  highestScore,
}

/// Model filter opsional untuk menyaring dan mengurutkan riwayat rekomendasi.
class HistoryFilter {
  final HistoryPeriodFilter period;
  final int? minMatchScore;
  final String? sunscreenType;
  final HistorySortOption sortBy;

  const HistoryFilter({
    this.period = HistoryPeriodFilter.all,
    this.minMatchScore,
    this.sunscreenType,
    this.sortBy = HistorySortOption.newest,
  });

  bool get hasActiveFilters =>
      period != HistoryPeriodFilter.all ||
      minMatchScore != null ||
      sunscreenType != null ||
      sortBy != HistorySortOption.newest;

  int get activeFilterCount {
    int count = 0;
    if (period != HistoryPeriodFilter.all) count++;
    if (minMatchScore != null) count++;
    if (sunscreenType != null) count++;
    if (sortBy != HistorySortOption.newest) count++;
    return count;
  }

  HistoryFilter copyWith({
    HistoryPeriodFilter? period,
    int? minMatchScore,
    bool clearMinMatchScore = false,
    String? sunscreenType,
    bool clearSunscreenType = false,
    HistorySortOption? sortBy,
  }) {
    return HistoryFilter(
      period: period ?? this.period,
      minMatchScore:
          clearMinMatchScore ? null : (minMatchScore ?? this.minMatchScore),
      sunscreenType:
          clearSunscreenType ? null : (sunscreenType ?? this.sunscreenType),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  HistoryFilter clear() => const HistoryFilter();

  /// Menyaring dan mengurutkan daftar [items] berdasarkan filter aktif.
  List<HistoryItem> apply(
    List<HistoryItem> items, {
    String searchQuery = '',
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final todayStart = DateTime(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
    );
    final query = searchQuery.trim().toLowerCase();

    final filtered = items.where((item) {
      if (query.isNotEmpty) {
        final matchesQuery =
            item.productName.toLowerCase().contains(query) ||
            item.brandName.toLowerCase().contains(query) ||
            item.recommendationCode.toLowerCase().contains(query);
        if (!matchesQuery) return false;
      }

      if (period != HistoryPeriodFilter.all) {
        final itemDate = DateTime(
          item.createdAt.year,
          item.createdAt.month,
          item.createdAt.day,
        );
        switch (period) {
          case HistoryPeriodFilter.today:
            if (itemDate != todayStart) return false;
            break;
          case HistoryPeriodFilter.last7Days:
            final minDate = todayStart.subtract(const Duration(days: 6));
            if (itemDate.isBefore(minDate)) return false;
            break;
          case HistoryPeriodFilter.last30Days:
            final minDate = todayStart.subtract(const Duration(days: 29));
            if (itemDate.isBefore(minDate)) return false;
            break;
          case HistoryPeriodFilter.all:
            break;
        }
      }

      if (minMatchScore != null && item.matchScore.round() < minMatchScore!) {
        return false;
      }

      if (sunscreenType != null &&
          item.sunscreenType.trim().toLowerCase() !=
              sunscreenType!.trim().toLowerCase()) {
        return false;
      }

      return true;
    }).toList();

    switch (sortBy) {
      case HistorySortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case HistorySortOption.oldest:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case HistorySortOption.highestScore:
        filtered.sort((a, b) {
          final scoreCmp = b.matchScore.compareTo(a.matchScore);
          if (scoreCmp != 0) return scoreCmp;
          return b.createdAt.compareTo(a.createdAt);
        });
    }

    return filtered;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HistoryFilter &&
        other.period == period &&
        other.minMatchScore == minMatchScore &&
        other.sunscreenType == sunscreenType &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode => Object.hash(period, minMatchScore, sunscreenType, sortBy);
}
