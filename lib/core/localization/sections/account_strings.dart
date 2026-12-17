/// Kumpulan teks untuk fitur Pengaturan Akun dan preferensi.
class AccountStrings {
  final bool isEn;

  const AccountStrings({required this.isEn});

  String get myAccount => isEn ? 'My Account' : 'Akun Saya';
  String get personalization => isEn ? 'Personalization' : 'Personalisasi';
  String get privacyAndSecurity =>
      isEn ? 'Privacy & Security' : 'Privasi & Keamanan';

  String get notifications => isEn ? 'Notifications' : 'Notifikasi';
  String get language => isEn ? 'Language' : 'Bahasa';
  String get themeMode => isEn ? 'Theme Mode' : 'Mode Tema';

  String get changePassword =>
      isEn ? 'Change Password' : 'Ganti Kata Sandi';
  String get accountAuth =>
      isEn ? 'Account Authentication' : 'Autentikasi Akun';
  String get signOut => isEn ? 'Sign Out' : 'Keluar';

  String get accountStatusLabel => isEn ? 'Account Status' : 'Status Akun';
  String get statusActive => isEn ? 'Active' : 'Aktif';
  String get statusInactive => isEn ? 'Inactive' : 'Nonaktif';

  String get signOutTitle => isEn ? 'Sign Out' : 'Keluar Akun';
  String signOutDescription(String userName) => isEn
      ? 'Are you sure you want to sign out of $userName\'s account? You will need to sign in again later.'
      : 'Apakah Anda yakin ingin keluar dari akun $userName? Anda perlu masuk kembali nanti.';
  String get signOutConfirm => isEn ? 'Yes, Sign Out' : 'Ya, Keluar';

  String get languageSheetTitle => isEn ? 'Select Language' : 'Pilih Bahasa';
  String get languageSheetDesc => isEn
      ? 'Choose the language you are most comfortable using in the app.'
      : 'Pilih bahasa yang paling nyaman untuk Anda gunakan di dalam aplikasi.';
  String get langIdTitle => 'Bahasa Indonesia';
  String get langIdSubtitle => isEn
      ? 'Use Indonesian as your primary language'
      : 'Gunakan Bahasa Indonesia sebagai bahasa utama';
  String get langEnTitle => 'English';
  String get langEnSubtitle => isEn
      ? 'Use English as your primary language'
      : 'Use English as your primary language';

  String get notificationSheetTitle =>
      isEn ? 'Notification Settings' : 'Pengaturan Notifikasi';
  String get notificationSheetDesc => isEn
      ? 'Choose the type of notifications you want to receive for the best experience.'
      : 'Pilih jenis notifikasi yang ingin Anda terima untuk pengalaman terbaik.';
  String get notifActiveTitle => isEn ? 'Active' : 'Aktif';
  String get notifActiveSubtitle => isEn
      ? 'Receive all promotional and recommendation notifications'
      : 'Terima semua notifikasi promo dan transaksi';
  String get notifOffTitle => isEn ? 'Off' : 'Nonaktif';
  String get notifOffSubtitle => isEn
      ? 'Turn off all app notifications'
      : 'Matikan semua notifikasi aplikasi';

  String get themeSheetTitle => isEn ? 'Theme Mode' : 'Mode Tema';
  String get themeSheetDesc => isEn
      ? 'Choose the visual style that best suits your eye comfort and activities.'
      : 'Pilih nuansa visual yang paling sesuai untuk kenyamanan mata dan aktivitas Anda.';
  String get themeLightTitle => isEn ? 'Light' : 'Terang';
  String get themeLightSubtitle => isEn
      ? 'App appearance with bright colors'
      : 'Tampilan aplikasi dengan warna cerah';
  String get themeDarkTitle => isEn ? 'Dark' : 'Gelap';
  String get themeDarkSubtitle => isEn
      ? 'App appearance with comfortable dark colors'
      : 'Tampilan aplikasi dengan warna gelap yang nyaman';
  String get themeSystemTitle => isEn ? 'Follow System' : 'Ikuti Sistem';
  String get themeSystemSubtitle => isEn
      ? 'Match the theme with your device settings'
      : 'Sesuaikan tema dengan pengaturan perangkat Anda';

  String localizeNotificationValue(String raw) {
    switch (raw) {
      case 'Aktif':
        return notifActiveTitle;
      case 'Nonaktif':
        return notifOffTitle;
      default:
        return raw;
    }
  }

  String localizeThemeValue(String raw) {
    switch (raw) {
      case 'Terang':
        return themeLightTitle;
      case 'Gelap':
        return themeDarkTitle;
      case 'Sistem':
        return themeSystemTitle;
      default:
        return raw;
    }
  }
}
