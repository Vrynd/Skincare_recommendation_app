/// Kumpulan teks umum, navigasi, dan label aksi yang digunakan lintas fitur.
class CommonStrings {
  final bool isEn;

  const CommonStrings({required this.isEn});

  String get guestUser => isEn ? 'User' : 'Pengguna';

  String get yes => isEn ? 'Yes' : 'Ya';
  String get no => isEn ? 'No' : 'Tidak';
  String get cancel => isEn ? 'Cancel' : 'Batal';
  String get apply => isEn ? 'Apply' : 'Terapkan';
  String get reset => 'Reset';
  String get save => isEn ? 'Save' : 'Simpan';
  String get delete => isEn ? 'Delete' : 'Hapus';
  String get close => isEn ? 'Close' : 'Tutup';
  String get confirm => isEn ? 'Confirm' : 'Konfirmasi';
  String get retry => isEn ? 'Try Again' : 'Coba Lagi';

  String get navHome => 'Home';
  String get navEvaluate => isEn ? 'Evaluate' : 'Evaluasi';
  String get navHistory => isEn ? 'History' : 'Riwayat';
  String get navAccount => isEn ? 'Account' : 'Akun Saya';

  String get searchHistoryHint =>
      isEn ? 'Search recommendation history...' : 'Cari riwayat rekomendasi...';

  String get allCategory => isEn ? 'All' : 'Semua';
  String get favoritesTooltip =>
      isEn ? 'Favorite Products' : 'Produk Favorit';

  String routeTitle(String route) {
    switch (route) {
      case '/home':
        return isEn ? 'Home' : 'Beranda';
      case '/riwayat':
      case '/history':
        return isEn ? 'History' : 'Riwayat';
      case '/profil':
      case '/profile':
        return isEn ? 'Profile' : 'Profil';
      case '/create-recommendation':
        return isEn ? 'Create Recommendation' : 'Buat Rekomendasi';
      case '/evaluation-result':
        return isEn ? 'Evaluation Result' : 'Hasil Evaluasi';
      case '/skin-profile':
        return isEn ? 'Skin Profile' : 'Profil Kulit';
      case '/products':
        return isEn ? 'All Sunscreen Products' : 'Semua Produk Sunscreen';
      case '/favorites':
        return isEn ? 'Favorite Products' : 'Produk Favorit';
      default:
        return isEn ? 'Page' : 'Halaman';
    }
  }
}
