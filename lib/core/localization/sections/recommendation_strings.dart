/// Kumpulan teks untuk fitur Formulir dan Hasil Rekomendasi.
class RecommendationStrings {
  final bool isEn;

  const RecommendationStrings({required this.isEn});

  String get screenTitle => isEn ? 'Recommendation' : 'Rekomendasi';
  String get tabRoutine => isEn ? 'Find Products' : 'Cari Produk';
  String get tabToday => isEn ? 'Today' : 'Hari Ini';
  String get resultTitle =>
      isEn ? 'Recommendation Results' : 'Hasil Rekomendasi';
  String get recommendedForYouTitle =>
      isEn ? 'Recommended For You' : 'Rekomendasi Untuk Anda';
  String get yourSunscreenTitle =>
      isEn ? 'Your Sunscreen' : 'Sunscreen Anda';

  // Form choices defaults
  String get singleChoiceHint =>
      isEn ? 'Skin Option Choices' : 'Opsi Pilihan Kulit';
  String get multipleChoiceHint =>
      isEn ? 'Skin Concern Choices' : 'Opsi Pilihan Masalah Kulit';

  // None skin concern
  String get noneConcernName => isEn ? 'None' : 'Tidak Ada';
  String get noneConcernDesc => isEn
      ? 'No specific skin concerns'
      : 'Tidak memiliki masalah kulit tertentu';

  // Form questions
  String get qSkinType =>
      isEn ? 'What is your skin type?' : 'Apa jenis kulitmu?';
  String get qSkinConcern => isEn
      ? 'What are your current skin concerns? (Max 2)'
      : 'Apa masalah kulitmu saat ini? (Maksimal 2)';
  String get qRoutineActivity => isEn
      ? 'What is your usual main activity when wearing sunscreen?'
      : 'Bagaimana kebiasaan aktivitas utamamu saat menggunakan sunscreen?';
  String get qTodayActivity => isEn
      ? 'What are your activity plans for today?'
      : 'Bagaimana rencanamu beraktivitas hari ini?';
  String get qTexture => isEn
      ? 'What sunscreen texture do you prefer?'
      : 'Tekstur sunscreen seperti apa yang kamu sukai?';
  String get qFinish => isEn
      ? 'What sunscreen finish do you want on your face?'
      : 'Bagaimana hasil akhir sunscreen pada wajah yang kamu inginkan?';
  String get qUsageTime => isEn
      ? 'When will you use this sunscreen?'
      : 'Kapan kamu akan menggunakan sunscreen ini besok?';

  String textureInfoTitle(String texture) =>
      isEn ? '$texture Texture' : 'Tekstur $texture';
  String finishInfoTitle(String finish) =>
      isEn ? '$finish Finish' : 'Hasil Akhir $finish';

  String activityLabel(String raw) {
    if (!isEn) return raw;
    switch (raw) {
      case 'Di Dalam Ruangan':
      case 'Dalam Ruangan (Indoor)':
        return 'Indoors';
      case 'Di Luar Ruangan':
      case 'Luar Ruangan Ringan':
        return 'Outdoors';
      case 'Luar Ruangan Intens':
        return 'Intense Outdoors';
      case 'Olahraga':
      case 'Olahraga / Sport':
        return 'Sports';
      case 'Berenang':
      case 'Berenang / Aktivitas Air':
        return 'Swimming';
      default:
        return raw;
    }
  }

  String activityFromCode(String? raw) {
    switch (raw) {
      case 'indoor':
        return isEn ? 'Indoors' : 'Di Dalam Ruangan';
      case 'outdoor_light':
        return isEn ? 'Outdoors' : 'Di Luar Ruangan';
      case 'outdoor_intense':
      case 'sport':
        return isEn ? 'Sports' : 'Olahraga';
      case 'swim':
        return isEn ? 'Swimming' : 'Berenang';
      default:
        return raw ?? '-';
    }
  }

  String usageTimeLabel(String raw) {
    if (!isEn) return raw;
    switch (raw) {
      case 'Pagi Hari':
        return 'Morning';
      case 'Siang Hari':
        return 'Afternoon';
      case 'Malam Hari':
        return 'Evening';
      default:
        return raw;
    }
  }

  String textureDescription(String texture) {
    if (!isEn) {
      return switch (texture) {
        'Gel' =>
          'Tekstur gel sangat ringan, berbahan dasar air, cepat meresap tanpa meninggalkan rasa lengket. Sangat cocok untuk kulit berminyak atau berjerawat karena meminimalisir penyumbatan pori-pori.',
        'Watery' =>
          'Tekstur watery cair seperti air, memberikan sensasi dingin dan hidrasi instan yang menyegarkan saat diaplikasikan. Ringan dan nyaman digunakan sehari-hari.',
        'Serum' =>
          'Tekstur serum cenderung cair-kental, diperkaya dengan konsentrasi bahan aktif tinggi untuk merawat kulit sekaligus melindunginya dari sinar UV.',
        'Cream' =>
          'Tekstur cream lebih pekat, kaya akan pelembap, dan sangat baik untuk menjaga hidrasi kulit kering. Memberikan perlindungan ekstra agar kulit tidak mudah terkelupas.',
        'Lotion' =>
          'Tekstur lotion memiliki keenceran sedang, mudah diratakan, dan memberikan kelembapan seimbang. Nyaman untuk tipe kulit kombinasi maupun normal.',
        'Milk' =>
          'Tekstur milk berwujud emulsi cair yang selembut susu, memberikan kelembapan sedang tanpa terasa berat, cocok untuk kulit sensitif atau kering.',
        'Stick' =>
          'Tekstur stick padat, praktis digunakan langsung pada wajah, dan ideal untuk re-apply di luar ruangan tanpa menyentuh wajah dengan tangan.',
        'Spray' || 'Mist' =>
          'Tekstur spray/mist berupa partikel air halus yang disemprotkan ke wajah, sangat praktis untuk re-apply sunscreen di atas makeup.',
        _ => '',
      };
    }

    return switch (texture) {
      'Gel' =>
        'Gel texture is ultra-lightweight, water-based, and absorbs quickly without stickiness. Ideal for oily or acne-prone skin to minimize clogged pores.',
      'Watery' =>
        'Watery texture feels fluid like water, delivering an instant cooling sensation and refreshing hydration. Light and comfortable for daily wear.',
      'Serum' =>
        'Serum texture is lightly viscous and enriched with high-concentration active ingredients to nourish skin while protecting against UV rays.',
      'Cream' =>
        'Cream texture is richer and deeply moisturizing, helping maintain hydration for dry skin and providing extra barrier protection against flaking.',
      'Lotion' =>
        'Lotion texture offers medium fluidity that spreads easily and delivers balanced moisture. Great for normal or combination skin.',
      'Milk' =>
        'Milk texture is a silky fluid emulsion offering moderate hydration without heaviness, suitable for dry or sensitive skin.',
      'Stick' =>
        'Stick texture is solid and convenient to glide directly onto skin, ideal for mess-free outdoor reapplication without touching your face.',
      'Spray' || 'Mist' =>
        'Spray/mist texture delivers fine droplets directly onto the face, making sunscreen reapplication over makeup effortless.',
      _ => '',
    };
  }

  String finishDescription(String finish) {
    if (!isEn) {
      return switch (finish) {
        'Matte' =>
          'Hasil akhir bebas kilap yang mengontrol minyak berlebih, membuat wajah tampak segar sepanjang hari. Sangat cocok untuk kulit berminyak.',
        'Dewy' || 'Dewy / Glowy' =>
          'Hasil akhir berkilau sehat yang memberikan efek kulit lembap, kenyal, dan tampak bercahaya alami. Sangat cocok untuk kulit kering.',
        'Natural' || 'Natural / Satin' =>
          'Hasil akhir seimbang yang meniru kilau alami kulit sehat, tidak terlalu mengkilap dan tidak terlalu kering. Sangat ideal untuk kulit normal atau kombinasi.',
        'Tone-Up' =>
          'Hasil akhir mencerahkan seketika (tone-up) secara natural untuk membantu menyamarkan warna kulit yang kusam dan memberikan efek segar.',
        _ => '',
      };
    }

    return switch (finish) {
      'Matte' =>
        'A shine-free finish that controls excess oil and keeps your face looking fresh all day. Great for oily skin.',
      'Dewy' || 'Dewy / Glowy' =>
        'A healthy luminous finish that leaves skin feeling hydrated, plump, and naturally radiant. Ideal for dry skin.',
      'Natural' || 'Natural / Satin' =>
        'A balanced satin finish that mimics healthy skin\'s natural sheen—neither too shiny nor too dry. Ideal for normal or combination skin.',
      'Tone-Up' =>
        'An instant natural brightening finish that helps even out dull skin tone for a fresh look.',
      _ => '',
    };
  }

  // UV / Location in form
  String get selectedLocationLabel =>
      isEn ? 'Selected Location' : 'Lokasi Pilihan';
  String get currentLocationLabel =>
      isEn ? 'Current Location' : 'Lokasi Saat Ini';
  String get tapToSelectCity =>
      isEn ? 'Tap to choose city' : 'Ketuk untuk pilih kota';
  String get riskCategoryLabel => isEn ? 'Risk Category' : 'Kategori Risiko';
  String get uvIndexValueLabel => isEn ? 'UV Index Value' : 'Nilai Indeks UV';
  String get loadingText => isEn ? 'Loading...' : 'Memuat...';
  String get serviceFailedText => isEn ? 'Service Failed' : 'Layanan Gagal';
  String get unavailableText => isEn ? 'Unavailable' : 'Tidak Tersedia';
  String get uvErrorBannerTitle =>
      isEn ? 'UV Index Service Disrupted' : 'Layanan Indeks UV Terganggu';
  String get uvErrorBannerDesc => isEn
      ? 'Failed to fetch UV index data from weather services. Please check your internet connection or try again shortly.'
      : 'Gagal mengambil data indeks UV dari satelit/layanan cuaca. Silakan periksa jaringan internet atau coba beberapa saat lagi.';

  // Create screen alerts & confirmations
  String get sessionMissing => isEn
      ? 'User session not found. Please sign in again.'
      : 'Sesi pengguna tidak ditemukan. Silakan login kembali.';
  String get incompleteForm => isEn
      ? 'Please complete all form options first.'
      : 'Silakan lengkapi semua pilihan formulir terlebih dahulu.';
  String get selectUsageTimeFirst => isEn
      ? 'Please select sunscreen usage time first.'
      : 'Silakan pilih waktu penggunaan sunscreen terlebih dahulu.';
  String get loadingCustomWeather => isEn
      ? 'Loading destination weather data... Try again in a moment.'
      : 'Sedang memuat data cuaca kota tujuan... Coba lagi sebentar.';
  String get waitingGps => isEn
      ? 'Waiting for GPS location data... Try again in a moment.'
      : 'Menunggu data lokasi GPS... Coba lagi sebentar.';
  String get locationPermissionBlocked => isEn
      ? 'Location permission is inactive. Please select your destination manually to continue.'
      : 'Izin akses lokasi tidak aktif. Silakan pilih lokasi tujuan secara manual untuk melanjutkan.';
  String get uvServiceUnavailable => isEn
      ? 'UV index service is unavailable. Today\'s recommendation cannot proceed.'
      : 'Layanan indeks UV sedang tidak dapat diakses. Rekomendasi hari ini tidak dapat dilanjutkan.';
  String get recommendationCreated => isEn
      ? 'Recommendation created based on your skin analysis.'
      : 'Rekomendasi berhasil dibuat berdasarkan analisis kulit Anda.';
  String get saveFailed =>
      isEn ? 'Failed to save recommendation.' : 'Gagal menyimpan rekomendasi.';
  String get confirmTitle =>
      isEn ? 'Confirm your details?' : 'Yakin data sudah benar?';
  String get confirmDescRoutine => isEn
      ? 'Make sure your product recommendation preferences are filled in validly.'
      : 'Pastikan preferensi pencarian rekomendasi produk terisi dengan valid.';
  String get confirmDescToday => isEn
      ? 'Make sure today\'s activity and preference details are accurate.'
      : 'Pastikan data aktivitas dan preferensi hari ini sudah sesuai.';
  String get confirmBtnRoutine =>
      isEn ? 'Find Recommendations' : 'Cari Rekomendasi';
  String get confirmBtnToday =>
      isEn ? 'Get Today\'s Recommendations' : 'Dapatkan Rekomendasi Hari Ini';

  // Location selector sheet
  String get locSheetTitle =>
      isEn ? 'Select UV Protection Location' : 'Pilih Lokasi Proteksi UV';
  String get useGps => isEn ? 'Use GPS' : 'Pakai GPS';
  String get locSheetDesc => isEn
      ? 'Search for a destination city to adjust your sunscreen protection target.'
      : 'Cari kota tujuan untuk menyesuaikan target proteksi sunscreen.';
  String get locSearchHint => isEn
      ? 'Search city or regency name...'
      : 'Cari nama kota atau kabupaten...';
  String get locPopularCities =>
      isEn ? 'POPULAR CITIES IN INDONESIA' : 'KOTA POPULER DI INDONESIA';
  String get locSearchResults => isEn ? 'SEARCH RESULTS' : 'HASIL PENCARIAN';
  String get locNotFound => isEn
      ? 'City not found. Try typing another city name.'
      : 'Kota tidak ditemukan. Coba ketik nama kota lain.';

  // Result screen
  String get loadingResultTitle =>
      isEn ? 'Loading recommendations...' : 'Memuat rekomendasi...';
  String get loadingResultDesc =>
      isEn ? 'Please wait a moment.' : 'Harap tunggu sebentar.';
  String get productsEmptyTitle =>
      isEn ? 'Products Unavailable' : 'Produk Belum Tersedia';
  String get productsEmptyDesc => isEn
      ? 'Product recommendations for your skin are not available yet.'
      : 'Rekomendasi produk untuk kulit Anda belum tersedia.';
  String get modeThresholdEmptyDesc => isEn
      ? 'No products meet the threshold for this mode.'
      : 'Tidak ada produk yang memenuhi ambang batas untuk mode ini.';

  String get skinTypeLabel => isEn ? 'Skin Type' : 'Jenis Kulit';
  String get skinConcernsLabel => isEn ? 'Skin Concerns' : 'Masalah Kulit';
  String get activityLabelTitle => isEn ? 'Activity' : 'Aktivitas';
  String get todayActivityLabelTitle =>
      isEn ? 'Today\'s Activity' : 'Aktivitas Hari Ini';
  String get textureLabel => isEn ? 'Texture' : 'Tekstur';
  String get finishLabel => isEn ? 'Finish' : 'Hasil Akhir';
  String get uvIndexLabel => isEn ? 'UV Index' : 'Indeks UV';
  String get locationLabel => isEn ? 'Location' : 'Lokasi';
  String get allergyLabel => isEn ? 'Allergy History' : 'Riwayat Alergi';

  String get ownedPromptTitle => isEn
      ? 'Of these 3 recommended products, do you already own one of them?'
      : 'Dari ke-3 produk yang direkomendasikan, apakah Anda memiliki salah satunya?';
  String get ownedPromptPrefix => isEn ? 'If not, ' : 'Jika tidak, ';
  String get ownedPromptLink => isEn
      ? 'search and choose a product you own'
      : 'cari dan pilih produk yang Anda miliki';
  String get ownedPromptSuffix => isEn
      ? ' at home to calculate its match score.'
      : ' di rumah untuk dihitung tingkat kecocokannya.';
  String get chooseAnotherProduct =>
      isEn ? 'Choose another product' : 'Pilih produk lain';

  String userOwnedNote(double score) {
    if (score >= 80.0) {
      return isEn
          ? 'This sunscreen formula aligns very well with your skin condition and today\'s sun protection needs.'
          : 'Formula sunscreen ini sangat selaras dengan kondisi kulit dan kebutuhan proteksi sinar matahari Anda hari ini.';
    }
    if (score >= 70.0) {
      return isEn
          ? 'This sunscreen meets your core UV protection criteria and skin type for today\'s activities.'
          : 'Sunscreen ini memenuhi kriteria dasar perlindungan UV dan jenis kulit Anda untuk aktivitas hari ini.';
    }
    if (score >= 55.0) {
      return isEn
          ? 'Usable today, though mind texture comfort or extra protection if sun exposure increases.'
          : 'Dapat digunakan saat ini, namun perhatikan kenyamanan tekstur atau perlindungan ekstra jika paparan matahari meningkat.';
    }
    return isEn
        ? 'This product\'s UV protection or formulation is less optimal for your current sun exposure intensity.'
        : 'Tingkat perlindungan UV atau kandungan produk ini kurang optimal untuk intensitas paparan matahari Anda saat ini.';
  }

  // User owned sunscreen sheet
  String get ownedSheetTitle => isEn
      ? 'Select a Sunscreen You Own'
      : 'Pilih Sunscreen yang Anda Miliki';
  String get ownedSheetDesc => isEn
      ? 'Choose a sunscreen you have at home to check how well it matches your skin condition and today\'s weather.'
      : 'Pilih sunscreen yang Anda miliki di rumah untuk mengetahui tingkat kecocokannya dengan kondisi kulit dan cuaca hari ini.';
  String get ownedSearchHint => isEn
      ? 'Search sunscreen brand or product name...'
      : 'Cari merk atau nama produk sunscreen...';
  String ownedSearchCount(int count) =>
      isEn ? 'SEARCH RESULTS ($count)' : 'HASIL PENCARIAN ($count)';
  String ownedOptionsCount(int count) =>
      isEn ? 'SUNSCREEN OPTIONS ($count)' : 'PILIHAN SUNSCREEN ($count)';
  String get ownedNotFound => isEn
      ? 'Sunscreen not found.\nTry typing another brand keyword.'
      : 'Sunscreen tidak ditemukan.\nCoba ketik kata kunci merk lainnya.';

  // Session summary sheet
  String get summaryErrorTitle =>
      isEn ? 'Failed to Load Context' : 'Gagal Memuat Konteks';
  String get summaryErrorDesc => isEn
      ? 'This recommendation context could not be found.'
      : 'Konteks rekomendasi ini tidak dapat ditemukan.';
  String get summaryTitle =>
      isEn ? 'Recommendation Summary' : 'Ringkasan Rekomendasi';
  String get summarySubtitle => isEn
      ? 'Your skin condition and environmental factors when seeking this recommendation'
      : 'Kondisi kulit dan faktor lingkungan Anda saat mencari rekomendasi ini';
  String get summaryTopProductsHeader =>
      isEn ? 'TOP RECOMMENDATIONS' : 'REKOMENDASI TERATAS';
  String get summaryParametersHeader =>
      isEn ? 'SESSION PARAMETERS' : 'PARAMETER SESI';
  String get summaryEnvironmentHeader =>
      isEn ? 'LOCATION & UV CONTEXT' : 'KONTEKS LOKASI & UV';
  String get viewFullResults =>
      isEn ? 'View Full Results' : 'Lihat Hasil Lengkap';
  String get avoidedIngredientsTitle =>
      isEn ? 'Avoided Ingredients' : 'Bahan yang Dihindari';

  // Recommendation card
  String matchCategoryLabel(String category) {
    switch (category) {
      case 'highly_recommended':
        return isEn ? 'Highly Recommended' : 'Sangat Direkomendasikan';
      case 'recommended':
        return isEn ? 'Recommended' : 'Direkomendasikan';
      case 'fairly_suitable':
        return isEn ? 'Fairly Suitable' : 'Cukup Sesuai';
      default:
        return isEn ? 'Suitable' : 'Sesuai';
    }
  }

  String usageTimeBadge(String time) {
    switch (time) {
      case 'morning_day':
        return isEn ? 'Morning / Day' : 'Pagi / Siang';
      case 'morning_and_night':
        return isEn ? 'Morning & Night' : 'Pagi & Malam';
      case 'night':
        return isEn ? 'Night' : 'Malam Hari';
      default:
        return time.replaceAll('_', ' ');
    }
  }

  String get contribUvProtection =>
      isEn ? 'UV Protection' : 'Proteksi UV';
  String get contribSkinType => isEn ? 'Skin Type' : 'Jenis Kulit';
  String get contribDailyActivity =>
      isEn ? 'Daily Activity' : 'Aktivitas Harian';
  String get contribSkinCondition =>
      isEn ? 'Skin Condition' : 'Kondisi Kulit';
  String get contribProductTexture =>
      isEn ? 'Product Texture' : 'Tekstur Produk';
  String get contribFinish => isEn ? 'Finish' : 'Hasil Akhir';

  String get cardMatchTitle =>
      isEn ? 'Product Match Level' : 'Tingkat Kesesuaian Produk';
  String get cardMatchDescRoutine => isEn
      ? 'Match percentage of the product formula with your skin type, daily activity, and chosen preferences.'
      : 'Persentase kecocokan formula produk dengan jenis kulit, aktivitas harian, dan preferensi yang Anda pilih.';
  String get cardMatchDescToday => isEn
      ? 'Match percentage of the product formula with today\'s UV protection needs, skin profile, and activity.'
      : 'Persentase kecocokan formula produk dengan kondisi proteksi UV hari ini, profil kulit, dan aktivitas Anda.';
  String get cardContributionHeader =>
      isEn ? 'SCORE CONTRIBUTION BREAKDOWN' : 'RINCIAN KONTRIBUSI SKOR';
  String get cardProtectionSpecs =>
      isEn ? 'Protection Specs' : 'Spesifikasi Proteksi';
  String get cardUsageTime => isEn ? 'Usage Time' : 'Waktu Penggunaan';
  String get cardBpomNumber => isEn ? 'BPOM Number' : 'Nomor BPOM';
  String get cardCloseDetail => isEn ? 'Close Details' : 'Tutup Detail';

  String allergyDisplay(String? status) {
    switch (status) {
      case 'none':
        return isEn ? 'No Allergies' : 'Tidak Ada Alergi';
      case 'unknown_ingredient':
        return isEn
            ? 'Yes, Unknown Ingredient'
            : 'Ada, Bahan Tidak Diketahui';
      case 'known_ingredient':
        return isEn ? 'Has Allergy History' : 'Ada Riwayat Alergi';
      default:
        return status ?? '-';
    }
  }

  String riskLevelDisplay(String? level) {
    switch (level) {
      case 'low':
        return isEn ? 'Low' : 'Rendah';
      case 'moderate':
        return isEn ? 'Moderate' : 'Sedang';
      case 'high':
        return isEn ? 'High' : 'Tinggi';
      case 'very_high':
        return isEn ? 'Very High' : 'Sangat Tinggi';
      case 'extreme':
        return isEn ? 'Extreme' : 'Ekstrem';
      default:
        return '-';
    }
  }

  String providerLoadError(String kind) {
    if (!isEn) return kind;
    switch (kind) {
      case 'form':
        return 'Failed to load recommendation form options.';
      case 'history':
        return 'Failed to load recommendation history.';
      case 'results':
        return 'Failed to load recommendation results.';
      case 'delete':
        return 'Failed to delete recommendation history.';
      case 'products':
        return 'Failed to load sunscreen products.';
      default:
        return kind;
    }
  }
}
