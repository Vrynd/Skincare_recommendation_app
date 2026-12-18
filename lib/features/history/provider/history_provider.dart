import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/sections/history_strings.dart';
import 'package:recommendation_app/features/history/models/history_filter.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';
import 'package:recommendation_app/features/history/service/history_service.dart';

/// Grup riwayat berdasarkan tanggal untuk tampilan kartu terkelompok per hari.
class HistoryDateGroup {
  final String title;
  final String dateLabel;
  final List<HistoryItem> items;

  const HistoryDateGroup({
    required this.title,
    required this.dateLabel,
    required this.items,
  });
}

class HistoryProvider extends ChangeNotifier {
  final HistoryService _historyService = HistoryService();

  List<HistoryItem> _historyItems = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  HistoryFilter _filter = const HistoryFilter();

  int _displayedCount = 8;
  bool _isLoadingMore = false;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _displayedCount < historyItems.length;
  int get displayedCount => _displayedCount;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  HistoryFilter get filter => _filter;
  List<HistoryItem> get rawHistoryItems => _historyItems;
  bool get hasAnyFilter =>
      _searchQuery.trim().isNotEmpty || _filter.hasActiveFilters;

  /// Mengembalikan list item yang sudah difilter berdasarkan pencarian & filter sheet
  List<HistoryItem> get historyItems {
    return _filter.apply(_historyItems, searchQuery: _searchQuery);
  }

  /// Mengembalikan list item yang ditampilkan sesuai batas lazy loading
  List<HistoryItem> get displayedHistoryItems {
    final items = historyItems;
    if (_displayedCount >= items.length) {
      return items;
    }
    return items.take(_displayedCount).toList();
  }

  /// Mengembalikan total riwayat secara keseluruhan (atau hasil pencarian)
  String get totalHistory {
    final list = _searchQuery.isNotEmpty ? historyItems : _historyItems;
    return list.length.toString();
  }

  /// Mengembalikan rata-rata match score dari seluruh riwayat (atau hasil pencarian)
  String get averageMatch {
    final list = _searchQuery.isNotEmpty ? historyItems : _historyItems;
    if (list.isEmpty) return '0%';
    final sum = list.fold<double>(0.0, (acc, item) => acc + item.matchScore);
    final avg = sum / list.length;
    return '${avg.round()}%';
  }

  /// Mengelompokkan riwayat yang sedang ditampilkan (lazy load) berdasarkan Hari (Bahasa Indonesia)
  Map<String, List<HistoryItem>> get groupedHistory =>
      getGroupedHistory(isEn: false);

  Map<String, List<HistoryItem>> getGroupedHistory({required bool isEn}) {
    final Map<String, List<HistoryItem>> groups = {};
    final strings = HistoryStrings(isEn: isEn);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final daysFull = strings.dayNames;
    final monthsFull = strings.monthNames;

    for (final item in displayedHistoryItems) {
      final date = item.createdAt;
      final localDate = DateTime(date.year, date.month, date.day);

      String key;
      if (localDate == today) {
        key = strings.today;
      } else if (localDate == yesterday) {
        key = strings.yesterday;
      } else {
        final dayName = daysFull[date.weekday - 1];
        final monthName = monthsFull[date.month - 1];
        key = '$dayName, ${date.day} $monthName ${date.year}';
      }

      if (!groups.containsKey(key)) {
        groups[key] = [];
      }
      groups[key]!.add(item);
    }

    return groups;
  }

  /// Mengelompokkan riwayat yang sedang ditampilkan menjadi daftar grup tanggal
  /// dengan label dua-bagian (`Hari Ini` + `18 Des 2026`).
  List<HistoryDateGroup> getGroupedHistorySections({required bool isEn}) {
    final strings = HistoryStrings(isEn: isEn);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final daysFull = strings.dayNames;
    final shortMonths = strings.shortMonths;

    final Map<DateTime, List<HistoryItem>> buckets = {};
    final List<DateTime> orderedDates = [];

    for (final item in displayedHistoryItems) {
      final date = item.createdAt;
      final localDate = DateTime(date.year, date.month, date.day);
      if (!buckets.containsKey(localDate)) {
        buckets[localDate] = [];
        orderedDates.add(localDate);
      }
      buckets[localDate]!.add(item);
    }

    return orderedDates.map((localDate) {
      final String title;
      if (localDate == today) {
        title = strings.today;
      } else if (localDate == yesterday) {
        title = strings.yesterday;
      } else {
        title = daysFull[localDate.weekday - 1];
      }

      final monthShort = shortMonths[localDate.month - 1];
      final dateLabel = '${localDate.day} $monthShort ${localDate.year}';

      return HistoryDateGroup(
        title: title,
        dateLabel: dateLabel,
        items: buckets[localDate]!,
      );
    }).toList();
  }

  /// Memuat lebih banyak item riwayat (lazy loading +8 item)
  Future<void> loadMoreHistory() async {
    if (_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    _displayedCount += 8;
    _isLoadingMore = false;
    notifyListeners();
  }

  /// Reset batas tampilan ke 8 item awal
  void resetPagination() {
    _displayedCount = 8;
    notifyListeners();
  }

  /// Memuat riwayat rekomendasi dari database
  Future<void> loadHistory(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    _displayedCount = 8;
    notifyListeners();

    try {
      _historyItems = await _historyService.fetchHistory(userId);
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat rekomendasi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menghapus satu sesi riwayat rekomendasi
  Future<bool> deleteSession(String sessionId) async {
    try {
      await _historyService.deleteHistorySession(sessionId);
      _historyItems.removeWhere((item) => item.sessionId == sessionId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus riwayat.';
      notifyListeners();
      return false;
    }
  }

  /// Mengatur kata kunci pencarian
  void setSearchQuery(String query) {
    _searchQuery = query;
    _displayedCount = 8;
    notifyListeners();
  }

  /// Mengatur filter opsional riwayat
  void setFilter(HistoryFilter nextFilter) {
    _filter = nextFilter;
    _displayedCount = 8;
    notifyListeners();
  }

  /// Mengatur ulang pencarian dan seluruh filter aktif
  void resetFilters() {
    _searchQuery = '';
    _filter = const HistoryFilter();
    _displayedCount = 8;
    notifyListeners();
  }

  /// Membersihkan pesan kesalahan
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
