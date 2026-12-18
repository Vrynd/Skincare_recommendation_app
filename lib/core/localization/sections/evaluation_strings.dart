import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';

/// Kumpulan teks untuk fitur Evaluasi Kecocokan Produk Sunscreen.
class EvaluationStrings {
  final bool isEn;

  const EvaluationStrings({required this.isEn});

  String get screenTitle =>
      isEn ? 'Product Evaluation' : 'Evaluasi Produk';
  String get screenSubtitle => isEn
      ? 'Check how well a sunscreen you own matches your skin, activity, and today\'s UV exposure.'
      : 'Periksa kecocokan sunscreen yang Anda miliki dengan kondisi kulit, aktivitas, dan kebutuhan UV.';

  // Product selection section
  String get sectionProductTitle =>
      isEn ? 'Sunscreen to Evaluate' : 'Produk Sunscreen yang Dievaluasi';
  String get uploadBoxTitle =>
      isEn ? 'Select Sunscreen Product' : 'Pilih Produk Sunscreen';
  String get uploadBoxReplaceTitle =>
      isEn ? 'Replace Sunscreen Product' : 'Ganti Produk Sunscreen';
  String get uploadBoxSubtitle => isEn
      ? 'Tap here to choose a product you own or currently use'
      : 'Ketuk area ini untuk memilih produk yang dimiliki atau digunakan';
  String get uploadBoxHint => isEn
      ? 'Available from active sunscreen catalog'
      : 'Tersedia dari katalog sunscreen aktif';
  String get selectedStatusLabel =>
      isEn ? 'Ready to evaluate' : 'Siap dievaluasi';
  String get removeProductTooltip => isEn ? 'Remove product' : 'Hapus produk';
  String get selectProductPlaceholderTitle =>
      isEn ? 'Choose Your Sunscreen' : 'Pilih Produk Sunscreen Anda';
  String get selectProductPlaceholderDesc => isEn
      ? 'Select a sunscreen you own or currently use from the catalog.'
      : 'Pilih sunscreen yang sudah dimiliki atau sedang Anda gunakan dari katalog.';
  String get changeProduct => isEn ? 'Change' : 'Ganti';
  String get pickProductBtn => isEn ? 'Select Product' : 'Pilih Produk';

  // Product picker sheet
  String get pickerTitle =>
      isEn ? 'Select Sunscreen to Evaluate' : 'Pilih Sunscreen untuk Dievaluasi';
  String get pickerDesc => isEn
      ? 'Search by brand or product name to check its compatibility with your profile.'
      : 'Cari berdasarkan merek atau nama produk untuk menilai kecocokannya dengan profil Anda.';
  String get pickerSearchHint => isEn
      ? 'Search brand or sunscreen name...'
      : 'Cari merek atau nama sunscreen...';
  String pickerCatalogCount(int count) =>
      isEn ? 'SUNSCREEN CATALOG ($count)' : 'KATALOG SUNSCREEN ($count)';
  String pickerSearchCount(int count) =>
      isEn ? 'SEARCH RESULTS ($count)' : 'HASIL PENCARIAN ($count)';
  String get pickerEmpty => isEn
      ? 'No matching sunscreen found.'
      : 'Produk sunscreen tidak ditemukan.';
  String get pickerLoadError => isEn
      ? 'Failed to load sunscreen catalog.'
      : 'Gagal memuat daftar produk sunscreen.';

  // Form questions
  String get qTexture => isEn
      ? 'What sunscreen texture do you prefer?'
      : 'Tekstur sunscreen apa yang Anda sukai?';
  String get qFinish => isEn
      ? 'What sunscreen finish do you want?'
      : 'Hasil akhir (finish) seperti apa yang Anda inginkan?';
  String get qActivity => isEn
      ? 'What is your main activity when using it?'
      : 'Aktivitas apa yang akan Anda lakukan saat memakainya?';
  String get daytimeForecastTag =>
      isEn ? 'Daytime Peak Forecast' : 'Prakiraan Puncak Siang';

  // Validation & CTA
  String get ctaEvaluate =>
      isEn ? 'Evaluate Compatibility' : 'Evaluasi Kecocokan';
  String get missingProduct => isEn
      ? 'Please select a sunscreen product to evaluate first.'
      : 'Silakan pilih produk sunscreen yang ingin dievaluasi terlebih dahulu.';
  String get incompleteForm => isEn
      ? 'Please complete your skin profile, activity, and preferences.'
      : 'Silakan lengkapi profil kulit, aktivitas, dan preferensi Anda.';
  String get evaluationFailed => isEn
      ? 'Unable to complete product evaluation. Please try again.'
      : 'Gagal memproses evaluasi produk. Silakan coba lagi.';

  // Result screen
  String get resultTitle =>
      isEn ? 'Evaluation Result' : 'Hasil Evaluasi';
  String get resultEmptyTitle =>
      isEn ? 'No Evaluation Result Yet' : 'Belum Ada Hasil Evaluasi';
  String get resultEmptyDesc => isEn
      ? 'Select a sunscreen and fill out your profile on the Evaluation tab first.'
      : 'Pilih produk sunscreen dan lengkapi profil Anda di menu Evaluasi terlebih dahulu.';
  String get matchScoreLabel =>
      isEn ? 'Compatibility Score' : 'Skor Kecocokan';
  String get summaryHeader => isEn ? 'SUMMARY' : 'RINGKASAN';
  String get evaluatedContextHeader =>
      isEn ? 'EVALUATION CONTEXT' : 'KONTEKS EVALUASI';
  String get criteriaBreakdownHeader =>
      isEn ? 'CRITERIA COMPARISON' : 'PERBANDINGAN PER KRITERIA';
  String get guidanceHeader =>
      isEn ? 'USAGE NOTES & OBSERVATIONS' : 'CATATAN PENGGUNAAN';
  String get alternativesHeader =>
      isEn ? 'BETTER-MATCHED ALTERNATIVES' : 'ALTERNATIF YANG LEBIH SESUAI';
  String get alternativesSubtitle => isEn
      ? 'Products from the catalog with a higher compatibility score for the same condition.'
      : 'Produk di katalog dengan skor kecocokan lebih tinggi untuk kondisi yang sama.';
  String get reEvaluateBtn =>
      isEn ? 'Evaluate Another Product' : 'Evaluasi Produk Lain';
  String get viewProductDetailBtn =>
      isEn ? 'View Product Details' : 'Lihat Detail Produk';

  // Live compact summary card on EvaluationScreen
  String criteriaMatchedCount(int matched, int total) =>
      isEn ? '$matched/$total criteria matched' : '$matched/$total kriteria sesuai';

  String liveFocusNote(EvaluationResult result) {
    final gaps = result.unmetOrPartialCriteria;
    if (gaps.isEmpty) {
      return isEn
          ? 'All key criteria align well with your profile and UV exposure.'
          : 'Seluruh kriteria utama selaras dengan profil dan paparan UV Anda.';
    }
    final labels = gaps.take(2).map((c) => criterionTitle(c.code)).join(', ');
    final suffix = gaps.length > 2 ? (isEn ? ', etc.' : ', dll.') : '';
    return isEn
        ? 'Needs attention: $labels$suffix'
        : 'Perlu perhatian: $labels$suffix';
  }

  String get viewDetailsLink =>
      isEn ? 'View Details' : 'Lihat Rincian';
  String get shortDisclaimer => isEn
      ? 'Product selection aid · Not a medical diagnosis'
      : 'Alat bantu pemilihan produk · Bukan diagnosis medis';
  String get liveProfileMissingNote => isEn
      ? 'Set up your Skin Profile first to see automatic compatibility results.'
      : 'Lengkapi Profil Kulit terlebih dahulu untuk melihat hasil kecocokan otomatis.';

  String verdictLabel(EvaluationVerdict verdict) {
    switch (verdict) {
      case EvaluationVerdict.highlySuitable:
        return isEn ? 'Highly Suitable' : 'Sangat Sesuai';
      case EvaluationVerdict.suitable:
        return isEn ? 'Suitable' : 'Sesuai';
      case EvaluationVerdict.fairlySuitable:
        return isEn ? 'Fairly Suitable' : 'Cukup Sesuai';
      case EvaluationVerdict.reconsider:
        return isEn ? 'Needs Reconsideration' : 'Perlu Dipertimbangkan Kembali';
    }
  }

  String verdictHeadlineSummary(EvaluationResult result) {
    final unmetCount = result.unmetOrPartialCriteria.length;
    switch (result.verdict) {
      case EvaluationVerdict.highlySuitable:
        return isEn
            ? 'This sunscreen aligns very well with your skin profile, activity, preferences, and current UV protection needs.'
            : 'Sunscreen ini sangat selaras dengan kondisi kulit, aktivitas, preferensi, serta kebutuhan proteksi UV Anda.';
      case EvaluationVerdict.suitable:
        return isEn
            ? 'This product meets your core needs well${unmetCount > 0 ? ' with minor adjustments on $unmetCount criteria.' : '.'}'
            : 'Produk ini sudah memenuhi kebutuhan utama Anda${unmetCount > 0 ? ' dengan beberapa catatan ringan pada $unmetCount kriteria.' : '.'}';
      case EvaluationVerdict.fairlySuitable:
        return isEn
            ? 'Usable as an option, though $unmetCount criteria do not fully align with your profile or UV conditions.'
            : 'Dapat digunakan, namun ada $unmetCount kriteria yang belum sepenuhnya selaras dengan profil atau kondisi UV Anda.';
      case EvaluationVerdict.reconsider:
        return isEn
            ? 'Several key aspects (such as UV protection, skin fit, or activity resistance) do not match your current needs.'
            : 'Beberapa aspek utama (seperti proteksi UV, kesesuaian kulit, atau ketahanan aktivitas) belum memenuhi kebutuhan Anda.';
    }
  }

  String criterionTitle(EvaluationCriterionCode code) {
    switch (code) {
      case EvaluationCriterionCode.uvProtection:
        return isEn ? 'UV Protection (SPF & PA)' : 'Proteksi UV (SPF & PA)';
      case EvaluationCriterionCode.skinType:
        return isEn ? 'Skin Type Fit' : 'Kesesuaian Jenis Kulit';
      case EvaluationCriterionCode.activity:
        return isEn ? 'Activity Resistance' : 'Ketahanan Aktivitas';
      case EvaluationCriterionCode.skinConcern:
        return isEn ? 'Skin Concern Support' : 'Dukungan Masalah Kulit';
      case EvaluationCriterionCode.texture:
        return isEn ? 'Texture Preference' : 'Preferensi Tekstur';
      case EvaluationCriterionCode.finish:
        return isEn ? 'Finish Preference' : 'Preferensi Hasil Akhir';
    }
  }

  String criterionStatusLabel(EvaluationCriterionResult item) {
    if (item.isFullyMet) return isEn ? 'Matched' : 'Sesuai';
    if (item.isPartiallyMet) return isEn ? 'Partial' : 'Sebagian';
    return isEn ? 'Mismatch' : 'Kurang';
  }

  String criterionComparisonLine(
    EvaluationCriterionResult item,
    EvaluationResult result,
  ) {
    final p = result.product;
    final input = result.input;
    switch (item.code) {
      case EvaluationCriterionCode.uvProtection:
        return isEn
            ? 'Product: ${p.spfLabel} ${p.paGrade} · Target (UV ${input.uvIndex.toStringAsFixed(1)}): SPF ${result.targetSpf} ${result.targetPa}'
            : 'Produk: ${p.spfLabel} ${p.paGrade} · Target (UV ${input.uvIndex.toStringAsFixed(1)}): SPF ${result.targetSpf} ${result.targetPa}';
      case EvaluationCriterionCode.skinType:
        final skinLabel = input.skinType.localizedName(isEn: isEn);
        return isEn ? 'Your skin: $skinLabel' : 'Profil Anda: $skinLabel';
      case EvaluationCriterionCode.activity:
        final resLabel = p.isVeryWaterResistant
            ? (isEn ? 'Very water-resistant' : 'Sangat tahan air')
            : (p.isWaterResistant
                ? (isEn ? 'Water-resistant' : 'Tahan air')
                : (isEn ? 'Non water-resistant' : 'Tidak tahan air'));
        return isEn ? 'Formula: $resLabel' : 'Formula: $resLabel';
      case EvaluationCriterionCode.skinConcern:
        final active =
            input.skinConcerns.where((c) => c.skinConcernId != 'none').toList();
        if (active.isEmpty) {
          return isEn ? 'No specific concerns selected' : 'Tidak ada masalah kulit spesifik';
        }
        final names = active.map((c) => c.localizedName(isEn: isEn)).join(', ');
        return isEn ? 'Target: $names' : 'Target: $names';
      case EvaluationCriterionCode.texture:
        final pTex = p.texture.isNotEmpty ? p.texture : '-';
        return isEn
            ? 'Product: $pTex · Preferred: ${input.texturePreferenceCode}'
            : 'Produk: $pTex · Pilihan: ${input.texturePreferenceCode}';
      case EvaluationCriterionCode.finish:
        final pFin = p.finish.isNotEmpty ? p.finish : '-';
        return isEn
            ? 'Product: $pFin · Preferred: ${input.finishPreferenceCode}'
            : 'Produk: $pFin · Pilihan: ${input.finishPreferenceCode}';
    }
  }

  String criterionExplanation(
    EvaluationCriterionResult item,
    EvaluationResult result,
  ) {
    final p = result.product;
    switch (item.code) {
      case EvaluationCriterionCode.uvProtection:
        if (item.isFullyMet) {
          return isEn
              ? 'SPF and PA ratings meet the minimum protection level for current UV intensity.'
              : 'Kadar SPF dan PA produk memenuhi kebutuhan proteksi minimum untuk indeks UV saat ini.';
        }
        if (p.paIsAssumed && item.degree >= 0.74) {
          return isEn
              ? 'SPF meets the target, while PA rating on the packaging is assumed (not explicitly stated).'
              : 'SPF memenuhi target, namun tingkat PA pada produk bersifat asumsi karena tidak tercantum eksplisit.';
        }
        if (item.isPartiallyMet) {
          return isEn
              ? 'Only one of SPF or PA meets the UV target; consider frequent reapplication or sun avoidance.'
              : 'Salah satu indikator (SPF atau PA) masih di bawah target UV; perhatikan pengulangan pemakaian.';
        }
        return isEn
            ? 'Both SPF and PA are below the recommended protection target for this UV level.'
            : 'Nilai SPF dan PA produk berada di bawah kebutuhan minimum proteksi untuk indeks UV saat ini.';

      case EvaluationCriterionCode.skinType:
        if (item.isFullyMet) {
          return isEn
              ? 'Product carries a direct suitability claim for your skin type.'
              : 'Produk memiliki klaim kecocokan langsung untuk jenis kulit Anda.';
        }
        if (item.isPartiallyMet) {
          return isEn
              ? 'Product uses a general/all-skin-types suitability claim rather than a targeted formula.'
              : 'Produk memakai klaim umum/semua jenis kulit, bukan formula khusus untuk tipe kulit Anda.';
        }
        return isEn
            ? 'No verified claim found for your skin type in the product specifications.'
            : 'Produk belum memiliki klaim kecocokan terverifikasi untuk jenis kulit Anda.';

      case EvaluationCriterionCode.activity:
        if (item.isFullyMet) {
          return isEn
              ? 'Formula resistance matches your activity intensity.'
              : 'Ketahanan formula produk sesuai dengan intensitas aktivitas Anda.';
        }
        if (item.isPartiallyMet) {
          return isEn
              ? 'Usable for light outdoor/water exposure, though stronger water resistance is preferable.'
              : 'Masih dapat digunakan, namun ketahanan air yang lebih tinggi lebih disarankan untuk aktivitas ini.';
        }
        return isEn
            ? 'Intense outdoor, sport, or swimming activities require a water-resistant formula.'
            : 'Aktivitas luar ruangan intens, olahraga, atau berenang membutuhkan sunscreen tahan air (water-resistant).';

      case EvaluationCriterionCode.skinConcern:
        if (item.isFullyMet) {
          return isEn
              ? 'Product claims and active support align with your selected skin concerns.'
              : 'Klaim produk dan bahan pendukung selaras dengan masalah kulit yang Anda pilih.';
        }
        if (item.isPartiallyMet) {
          return isEn
              ? 'Partially supports your selected skin concerns.'
              : 'Mendukung sebagian masalah kulit yang Anda pilih.';
        }
        return isEn
            ? 'No specific claim supporting your selected skin concerns.'
            : 'Produk tidak memiliki klaim khusus untuk mengatasi masalah kulit yang Anda pilih.';

      case EvaluationCriterionCode.texture:
        if (item.isFullyMet) {
          return isEn
              ? 'Matches your preferred sunscreen texture.'
              : 'Tekstur produk sama persis dengan preferensi Anda.';
        }
        if (item.isPartiallyMet) {
          return isEn
              ? 'Texture differs slightly but belongs to a similar formulation family.'
              : 'Tekstur sedikit berbeda namun masih dalam kelompok sediaan yang mirip.';
        }
        return isEn
            ? 'Texture differs from your preferred feel; may affect daily comfort.'
            : 'Tekstur berbeda dari preferensi Anda sehingga dapat memengaruhi kenyamanan pakai.';

      case EvaluationCriterionCode.finish:
        if (item.isFullyMet) {
          return isEn
              ? 'Matches your desired cosmetic finish.'
              : 'Hasil akhir produk sesuai dengan preferensi tampilan yang Anda inginkan.';
        }
        if (item.isPartiallyMet) {
          return isEn
              ? 'Finish sits adjacent to your preference on the cosmetic spectrum.'
              : 'Hasil akhir berdekatan dengan preferensi Anda (mis. matte ↔ natural atau natural ↔ dewy).';
        }
        return isEn
            ? 'Finish differs significantly from your preferred look.'
            : 'Hasil akhir berbeda jauh dari preferensi tampilan yang Anda pilih.';
    }
  }

  List<String> buildGuidanceTips(EvaluationResult result) {
    final tips = <String>[];
    final uvItem = result.criterionFor(EvaluationCriterionCode.uvProtection);
    final actItem = result.criterionFor(EvaluationCriterionCode.activity);
    final skinItem = result.criterionFor(EvaluationCriterionCode.skinType);

    if (!uvItem.isFullyMet) {
      tips.add(
        isEn
            ? 'Because UV protection is below target for UV ${result.input.uvIndex.toStringAsFixed(1)}, apply generously (two-finger rule) and reapply every 2 hours when outdoors.'
            : 'Karena proteksi UV belum memenuhi target indeks UV ${result.input.uvIndex.toStringAsFixed(1)}, aplikasikan cukup tebal (aturan dua jari) dan ulangi tiap 2 jam saat di luar ruangan.',
      );
    }
    if (!actItem.isFullyMet) {
      tips.add(
        isEn
            ? 'Without sufficient water resistance, sweat or water contact can reduce UV film coverage faster—reapply right after sweating or toweling.'
            : 'Tanpa klaim tahan air yang memadai, keringat atau air dapat melunturkan lapisan sunscreen lebih cepat—segera aplikasikan ulang setelah berkeringat.',
      );
    }
    if (!skinItem.isFullyMet) {
      tips.add(
        isEn
            ? 'Perform a small patch test on the jawline or inner arm before full-face daily use if your skin tends to react.'
            : 'Lakukan uji tempel (patch test) di area rahang atau lengan sebelum pemakaian rutin di seluruh wajah jika kulit Anda mudah bereaksi.',
      );
    }
    if (result.avoidIngredientAlerts.isNotEmpty) {
      final listStr = result.avoidIngredientAlerts.join(', ');
      tips.add(
        isEn
            ? 'Contains potential sensitivity triggers ($listStr). Observe skin comfort if you have sensitive skin.'
            : 'Produk mengandung bahan yang berpotensi memicu sensitivitas ($listStr). Perhatikan kenyamanan kulit bila kulit Anda sensitif.',
      );
    }
    if (tips.isEmpty) {
      tips.add(
        isEn
            ? 'Apply 15–30 minutes before sun exposure and reapply every 2–3 hours to maintain consistent UV protection.'
            : 'Gunakan 15–30 menit sebelum terpapar matahari dan lakukan re-apply setiap 2–3 jam agar perlindungan tetap optimal.',
      );
    }
    return tips;
  }

  String get disclaimerTitle =>
      isEn ? 'Non-Medical Guidance Notice' : 'Catatan Batasan Layanan';
  String get disclaimerBody => isEn
      ? 'This evaluation serves solely as a product-selection aid by comparing product specifications against your skin profile, preferences, and UV conditions. It is not intended for medical or dermatological diagnosis.'
      : 'Fitur evaluasi ini berfungsi sebagai alat bantu pemilihan produk berdasarkan perbandingan karakteristik produk dengan profil kulit, preferensi, dan kondisi lingkungan. Hasil ini tidak digunakan untuk diagnosis medis.';
}
