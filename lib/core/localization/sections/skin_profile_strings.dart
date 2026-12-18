/// Kumpulan teks untuk fitur Profil Kulit pada Akun, Evaluasi, dan Rekomendasi.
class SkinProfileStrings {
  final bool isEn;

  const SkinProfileStrings({required this.isEn});

  String get screenTitle => isEn ? 'Skin Profile' : 'Profil Kulit';
  String get screenSubtitle => isEn
      ? 'Save your skin profile once to reuse across recommendations and product evaluations.'
      : 'Simpan profil kulit Anda sekali untuk digunakan langsung di rekomendasi maupun evaluasi produk.';

  String get accountTileTitle => isEn ? 'Skin Profile' : 'Profil Kulit';
  String get accountNotSet =>
      isEn ? 'Not set · Tap to complete' : 'Belum diatur · Ketuk untuk atur';

  String get saveBtn =>
      isEn ? 'Save Skin Profile' : 'Simpan Profil Kulit';
  String get updateBtn =>
      isEn ? 'Update Skin Profile' : 'Perbarui Profil Kulit';
  String get resetBtn => isEn ? 'Clear Profile' : 'Hapus Profil';
  String get savedToast => isEn
      ? 'Skin profile saved successfully.'
      : 'Profil kulit berhasil disimpan.';
  String get clearedToast =>
      isEn ? 'Skin profile cleared.' : 'Profil kulit dihapus.';
  String get incompleteError => isEn
      ? 'Please complete skin type, activity, texture, and finish preferences.'
      : 'Silakan lengkapi jenis kulit, aktivitas, tekstur, dan hasil akhir terlebih dahulu.';

  // Summary card on Evaluation screen
  String get summaryTitle =>
      isEn ? 'Your Skin Profile' : 'Profil Kulit Anda';
  String get summaryEmptyTitle =>
      isEn ? 'Skin Profile Not Set Yet' : 'Profil Kulit Belum Diatur';
  String get summaryEmptyDesc => isEn
      ? 'Set up your skin type, concerns, activity, and preferences once so you do not need to fill this form again.'
      : 'Atur jenis kulit, masalah kulit, aktivitas, dan preferensi Anda sekali di Akun Saya agar tidak perlu mengisi formulir berulang kali.';
  String get setupProfileBtn =>
      isEn ? 'Set Up Skin Profile' : 'Atur Profil Kulit';
  String get editProfileAction => isEn ? 'Edit Profile' : 'Ubah Profil';
  String get quickActivityOverride =>
      isEn ? 'Tap to adjust activity' : 'Ketuk untuk ubah aktivitas';
  String get missingProfileBeforeEval => isEn
      ? 'Please set up your Skin Profile first before running an evaluation.'
      : 'Silakan lengkapi Profil Kulit Anda terlebih dahulu sebelum melakukan evaluasi.';

  // Quick-apply banner on Create Recommendation screen
  String get recUseProfileTitle =>
      isEn ? 'Use Saved Skin Profile' : 'Gunakan Profil Kulit Tersimpan';
  String get recApplyBtn => isEn ? 'Apply' : 'Terapkan';
  String get recAppliedBadge => isEn ? 'Applied' : 'Diterapkan';
  String get recAppliedToast => isEn
      ? 'Form filled from your saved Skin Profile. You can still adjust any option.'
      : 'Formulir diisi dari Profil Kulit Anda. Anda tetap dapat mengubah pilihan secara manual.';
  String get recSetupPrompt => isEn
      ? 'Save your Skin Profile in Account for 1-tap auto-fill.'
      : 'Simpan Profil Kulit di Akun Saya agar pengisian formulir lebih cepat.';
  String get recSetupLink => isEn ? 'Set up now' : 'Atur sekarang';
}
