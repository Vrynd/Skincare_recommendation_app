/// Kumpulan teks untuk fitur Profil Kulit pada Akun, Evaluasi, dan Rekomendasi.
class SkinProfileStrings {
  final bool isEn;

  const SkinProfileStrings({required this.isEn});

  String get screenTitle => isEn ? 'Skin Profile' : 'Profil Kulit';
  String get screenSubtitle => isEn
      ? 'Save your skin profile once to reuse across recommendations and product evaluations.'
      : 'Simpan profil kulit Anda sekali untuk digunakan langsung di rekomendasi maupun evaluasi produk.';

  // Section headers & settings labels on Skin Profile screen
  String get sectionSkinCondition =>
      isEn ? 'SKIN CONDITION' : 'KONDISI KULIT';
  String get sectionPreferences =>
      isEn ? 'HABITS & PREFERENCES' : 'KEBIASAAN & PREFERENSI';
  String get notSelectedLabel => isEn ? 'Select' : 'Pilih';
  String get applySelectionBtn => isEn ? 'Apply' : 'Terapkan';
  String get concernMaxHint =>
      isEn ? 'Select up to 2 concerns' : 'Pilih maksimal 2 masalah kulit';

  // Status & freshness indicator on Skin Profile screen
  String get statusSectionLabel =>
      isEn ? 'LAST UPDATED' : 'TERAKHIR DIPERBARUI';
  String get statusNotSetBadge => isEn ? 'Not Set' : 'Belum Diatur';
  String get statusFreshBadge => isEn ? 'Up to Date' : 'Aktual';
  String get statusReviewBadge => isEn ? 'Review' : 'Tinjau Ulang';
  String get statusNotSetTitle =>
      isEn ? 'No skin profile saved yet' : 'Profil kulit belum disimpan';
  String get statusNotSetDesc => isEn
      ? 'Complete the 5 steps below to save your baseline profile.'
      : 'Lengkapi 5 langkah di bawah untuk menyimpan kondisi kulit Anda.';
  String get warningTitleDefault =>
      isEn ? 'Profile Notice' : 'Catatan Profil';
  String get warningTitleStale =>
      isEn ? 'Review Suggested' : 'Perlu Tinjau Ulang';
  String get bottomWarningDefault => isEn
      ? 'Used across recommendations & evaluations — update anytime if your skin condition changes.'
      : 'Digunakan di rekomendasi & evaluasi produk — perbarui kapan saja jika kondisi kulit berubah.';
  String bottomWarningStale(int days) => isEn
      ? 'Not updated for $days days. Update your profile if your skin condition has changed.'
      : 'Sudah $days hari belum diperbarui. Perbarui jika kondisi kulit Anda berubah agar hasil tetap akurat.';

  String relativeUpdatedLabel(int days) {
    if (days <= 0) return isEn ? 'Today' : 'Hari ini';
    if (days == 1) return isEn ? 'Yesterday' : 'Kemarin';
    return isEn ? '$days days ago' : '$days hari lalu';
  }

  String formattedUpdatedAt(DateTime dateTime) {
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
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day} $month ${local.year} · $hour:$minute';
  }

  String get accountTileTitle => isEn ? 'Skin Profile' : 'Profil Kulit';
  String get accountNotSet =>
      isEn ? 'Not set · Tap to complete' : 'Belum diatur · Ketuk untuk atur';

  String get saveBtn =>
      isEn ? 'Save Skin Profile' : 'Simpan Profil Kulit';
  String get updateBtn =>
      isEn ? 'Update Skin Profile' : 'Perbarui Profil Kulit';
  String get slideToSaveBtn =>
      isEn ? 'Slide to save profile' : 'Geser untuk menyimpan';
  String get slideToUpdateBtn =>
      isEn ? 'Slide to update profile' : 'Geser untuk memperbarui';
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
