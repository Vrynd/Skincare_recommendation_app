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

  String get emptyTitle => isEn ? 'No History Yet' : 'Belum Ada Riwayat';
  String get emptyDescription => isEn
      ? 'Your sunscreen recommendation search history will appear here.'
      : 'Riwayat pencarian rekomendasi sunscreen Anda akan muncul di sini.';
  String get searchEmptyDescription => isEn
      ? 'No history found matching your keywords.'
      : 'Tidak menemukan riwayat yang cocok dengan kata kunci.';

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
