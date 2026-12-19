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

  // Account Profile screen
  String get profileTitle => isEn ? 'Account Profile' : 'Profil Akun';
  String get profileInfoSection =>
      isEn ? 'ACCOUNT INFORMATION' : 'INFORMASI AKUN';
  String get profileDetailSection => isEn ? 'ACCOUNT DETAILS' : 'DETAIL AKUN';
  String get fullNameLabel => isEn ? 'Full Name' : 'Nama Lengkap';
  String get fullNameHint =>
      isEn ? 'Enter your full name' : 'Masukkan nama lengkap Anda';
  String get fullNameRequired =>
      isEn ? 'Full name cannot be empty' : 'Nama lengkap tidak boleh kosong';
  String get fullNameTooShort => isEn
      ? 'Full name must be at least 2 characters'
      : 'Nama lengkap minimal 2 karakter';
  String get emailLabel => 'Email';
  String get userCodeLabel => isEn ? 'User Code' : 'Kode Pengguna';
  String get joinedSinceLabel => isEn ? 'Joined Since' : 'Bergabung Sejak';
  String get lastUpdatedLabel =>
      isEn ? 'Last Updated' : 'Terakhir Diperbarui';
  String get changePhotoBtn => isEn ? 'Change Photo' : 'Ubah Foto';
  String get removePhotoBtn => isEn ? 'Remove Photo' : 'Hapus Foto';
  String get photoHelperNote =>
      isEn ? 'Max 4 MB · JPG format' : 'Maks. 4 MB · Format JPG';
  String get photoSheetTitle =>
      isEn ? 'Profile Photo' : 'Foto Profil';
  String get photoSheetDesc => isEn
      ? 'Choose an image source to update your account photo.'
      : 'Pilih sumber gambar untuk memperbarui foto profil Anda.';
  String get pickFromGallery =>
      isEn ? 'Choose from Gallery' : 'Pilih dari Galeri';
  String get takeFromCamera =>
      isEn ? 'Take a Photo' : 'Ambil dari Kamera';
  String get photoTooLargeError => isEn
      ? 'Photo exceeds the 4 MB limit. Please choose a smaller image.'
      : 'Ukuran foto melebihi batas 4 MB. Silakan pilih gambar lain.';
  String get photoPickError => isEn
      ? 'Could not open image picker.'
      : 'Gagal membuka pemilih gambar.';
  String get saveProfileBtn =>
      isEn ? 'Save Changes' : 'Simpan Perubahan';
  String get profileSavedToast => isEn
      ? 'Account profile updated successfully.'
      : 'Profil akun berhasil diperbarui.';

  String formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    const monthsId = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    const monthsEn = [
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
    ];
    final month = (isEn ? monthsEn : monthsId)[local.month - 1];
    return '${local.day} $month ${local.year}';
  }

  String formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${formatDate(dateTime)} · $hour:$minute';
  }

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
