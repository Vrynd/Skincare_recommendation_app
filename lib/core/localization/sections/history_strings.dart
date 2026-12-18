import 'package:recommendation_app/features/history/models/history_filter.dart';

/// Kumpulan teks untuk fitur Riwayat Rekomendasi.
class HistoryStrings {
  final bool isEn;

  const HistoryStrings({required this.isEn});

  String get screenTitle =>
      isEn ? 'Recommendation History' : 'Riwayat Rekomendasi';
  String get today => isEn ? 'Today' : 'Hari Ini';
  String get yesterday => isEn ? 'Yesterday' : 'Kemarin';

  List<String> get dayNames => isEn
      ? const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ]
      : const [
          'Senin',
          'Selasa',
          'Rabu',
          'Kamis',
          'Jumat',
          'Sabtu',
          'Minggu',
        ];

  List<String> get monthNames => isEn
      ? const [
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December',
        ]
      : const [
          'Januari',
          'Februari',
          'Maret',
          'April',
          'Mei',
          'Juni',
          'Juli',
          'Agustus',
          'September',
          'Oktober',
          'November',
          'Desember',
        ];

  List<String> get shortMonths => isEn
      ? const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ]
      : const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'Mei',
          'Jun',
          'Jul',
          'Agt',
          'Sep',
          'Okt',
          'Nov',
          'Des',
        ];

  String get statTotalHistory => isEn ? 'Total History' : 'Total Riwayat';
  String get statAvgMatch => isEn ? 'Avg Match' : 'Rerata Cocok';
  String matchPercent(int pct) => isEn ? '$pct% Match' : '$pct% Cocok';

  String get emptyTitle => isEn ? 'No History Yet' : 'Belum Ada Riwayat';
  String get notFoundTitle =>
      isEn ? 'No Matching History' : 'Riwayat Tidak Ditemukan';
  String get emptyDescription => isEn
      ? 'Your sunscreen recommendation search history will appear here.'
      : 'Riwayat pencarian rekomendasi sunscreen Anda akan muncul di sini.';
  String get searchEmptyDescription => isEn
      ? 'No history matches your search or selected filters.'
      : 'Tidak ada riwayat yang cocok dengan pencarian atau filter yang dipilih.';

  String showingHistoryCount(int count) =>
      isEn ? 'Showing $count records' : 'Menampilkan $count riwayat';
  String get resetFilter => isEn ? 'Reset Filter' : 'Reset Filter';
  String get resetAllFilters =>
      isEn ? 'Reset All Filters' : 'Reset Semua Filter';

  // Filter sheet
  String get filterSheetTitle => isEn ? 'Filter History' : 'Filter Riwayat';
  String get filterSortBy => isEn ? 'Sort By' : 'Urutkan';
  String get filterPeriod => isEn ? 'Time Period' : 'Periode Waktu';
  String get filterMinScore =>
      isEn ? 'Minimum Match Score' : 'Minimal Kecocokan';
  String get filterSunscreenType =>
      isEn ? 'Sunscreen Type' : 'Tipe Sunscreen';
  String showMatchingHistory(int count) =>
      isEn ? 'Show $count Records' : 'Tampilkan $count Riwayat';

  String sortOptionLabel(HistorySortOption option) {
    switch (option) {
      case HistorySortOption.newest:
        return isEn ? 'Newest' : 'Terbaru';
      case HistorySortOption.oldest:
        return isEn ? 'Oldest' : 'Terlama';
      case HistorySortOption.highestScore:
        return isEn ? 'Highest Match' : 'Skor Tertinggi';
    }
  }

  String periodFilterLabel(HistoryPeriodFilter period) {
    switch (period) {
      case HistoryPeriodFilter.all:
        return isEn ? 'All' : 'Semua';
      case HistoryPeriodFilter.today:
        return today;
      case HistoryPeriodFilter.last7Days:
        return isEn ? 'Last 7 Days' : '7 Hari Terakhir';
      case HistoryPeriodFilter.last30Days:
        return isEn ? 'Last 30 Days' : '30 Hari Terakhir';
    }
  }

  String get deleteSheetTitle => isEn ? 'Delete History' : 'Hapus Riwayat';
  String deleteNamedConfirmDesc(String name) => isEn
      ? 'Are you sure you want to remove "$name" from your recommendation history?'
      : 'Apakah Anda yakin ingin menghapus "$name" dari riwayat rekomendasi Anda?';
  String get deleteSingleItemDesc => isEn
      ? 'Are you sure you want to remove this product recommendation from your history?'
      : 'Apakah Anda yakin ingin menghapus rekomendasi produk ini dari riwayat Anda?';
  String get deleteConfirm => isEn ? 'Yes, Delete' : 'Ya, Hapus';
  String get deleteSuccess =>
      isEn ? 'History deleted successfully' : 'Riwayat berhasil dihapus';
  String get loadError => isEn
      ? 'Failed to load recommendation history.'
      : 'Gagal memuat riwayat rekomendasi.';
  String get deleteError =>
      isEn ? 'Failed to delete history.' : 'Gagal menghapus riwayat.';
}
