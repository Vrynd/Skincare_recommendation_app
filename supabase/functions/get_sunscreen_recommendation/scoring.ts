import { WEIGHTS, ACTIVE_WEIGHT_SUM, TEXTURE_GROUPS, FINISH_NEIGHBORS } from "./constants.ts";
import { comparePaGrade } from "./utils.ts";


/**
 * C1: Evaluasi Derajat Kecocokan Proteksi UV (s_i1)
 * Nilai:
 * - 1.0 jika SPF dan PA memenuhi target perlindungan UV
 * - 0.5 jika hanya salah satu (SPF atau PA) yang memenuhi target
 * - 0.0 jika keduanya tidak memenuhi target
 * Jika PA tidak tercantum di label (pa_is_assumed), pemenuhan PA hanya
 * diberi setengah kredit karena datanya belum pasti:
 * - 0.75 jika SPF terpenuhi dan PA (asumsi) terpenuhi
 * - 0.25 jika hanya PA (asumsi) yang terpenuhi
 */
export function calculateUvProtectionScore(
  productSpf: number,
  productPa: string,
  targetSpf: number,
  targetPa: string,
  paIsAssumed = false
): number {
  const isSpfMet = productSpf >= targetSpf;
  const isPaMet = comparePaGrade(productPa, targetPa);
  const paCredit = isPaMet ? (paIsAssumed ? 0.25 : 0.5) : 0;
  const spfCredit = isSpfMet ? 0.5 : 0;
  return spfCredit + paCredit;
}

/**
 * C2: Evaluasi Derajat Kecocokan Jenis Kulit (s_i2)
 * Nilai:
 * - suitability_level (0-1) jika produk memiliki klaim untuk jenis kulit pengguna.
 *   Klaim tertarget bernilai 1.0, klaim generik "semua jenis kulit" lebih rendah.
 * - 0.6 jika produk memiliki klaim netral (normal) — dibatasi agar tidak melebihi
 *   tingkat klaim yang tercatat
 * - 0.0 jika tidak ada kecocokan yang terverifikasi
 */
export function calculateSkinTypeScore(
  userSkinCode: string,
  productSkinLevels: Record<string, number>
): number {
  const ownLevel = productSkinLevels[userSkinCode];
  if (ownLevel !== undefined) {
    return ownLevel;
  }
  // Formula netral / untuk semua jenis kulit
  const neutralLevel = productSkinLevels['normal'] ?? productSkinLevels['all_skin_types'];
  if (neutralLevel !== undefined || userSkinCode === 'normal') {
    return Math.min(0.6, neutralLevel ?? 0.6);
  }
  return 0.0;
}

/**
 * C3: Evaluasi Derajat Kecocokan Aktivitas Harian (s_i3)
 * Nilai:
 * - 1.0 untuk aktivitas dalam ruangan (indoor, tanpa syarat ketahanan air)
 * - 1.0 untuk outdoor ringan jika produk water-resistant; 0.5 jika tanpa klaim water-resistant
 * - 1.0 untuk outdoor intensif & olahraga JIKA produk water-resistant; 0.0 jika tidak
 * - Untuk renang: 1.0 jika very water-resistant (80 menit); 0.5 jika water-resistant (40 menit); 0.0 jika tidak
 */
export function calculateActivityScore(
  activity: string,
  product: { is_water_resistant?: boolean; is_very_water_resistant?: boolean }
): number {
  const isWaterResistant = product.is_water_resistant === true || product.is_very_water_resistant === true;

  if (activity === 'indoor') {
    return 1.0;
  }

  if (activity === 'outdoor_light') {
    return isWaterResistant ? 1.0 : 0.5;
  }

  if (activity === 'outdoor_intense' || activity === 'sport') {
    return isWaterResistant ? 1.0 : 0.0;
  }

  if (activity === 'swim') {
    if (product.is_very_water_resistant) return 1.0;
    if (product.is_water_resistant) return 0.5;
    return 0.0;
  }

  return 0.0;
}

/**
 * C4: Evaluasi Derajat Kecocokan Masalah Kulit (s_i4)
 * Nilai:
 * Rata-rata kekuatan klaim (claim_strength 0-1) untuk setiap masalah yang dipilih:
 * - 1.0 klaim resmi, 0.85 bukti bahan aktif, 0.7 flag formula (non-comedogenic /
 *   oil-free untuk jerawat), 0.6 label tanpa bukti, 0.0 tidak ada klaim
 * - 1.0 jika pengguna tidak memilih masalah khusus
 * Catatan: dukungan non-comedogenic/oil-free untuk jerawat kini disimpan sebagai
 * data di product_skin_concerns (migration 20261218000000), bukan dihitung di sini.
 */
export function calculateSkinConcernScore(
  userConcernCodes: string[],
  productConcernStrengths: Record<string, number>
): number {
  const activeConcerns = (userConcernCodes || []).filter(c => c && c !== 'none');
  if (activeConcerns.length === 0) {
    return 1.0;
  }

  let total = 0;
  for (const concern of activeConcerns) {
    total += productConcernStrengths[concern] ?? 0;
  }

  return Math.round((total / activeConcerns.length) * 100) / 100;
}

/**
 * C5: Evaluasi Derajat Kecocokan Preferensi Tekstur (s_i5)
 * Nilai:
 * - 1.0 jika tekstur persis sesuai preferensi
 * - 0.5 jika tekstur berada dalam kelompok sediaan sejenis (gel-serum-watery, cream-lotion-milk, spray-mist, stick)
 * - 0.0 jika berada pada kelompok berbeda
 */
export function calculateTextureScore(
  texturePreference: string | null,
  productTexture: string
): number {
  if (!texturePreference) {
    return 1.0;
  }

  const pTex = (productTexture || '').toLowerCase();
  const uTex = texturePreference.toLowerCase();

  if (pTex === uTex) {
    return 1.0;
  }

  // Cek apakah satu kelompok serumpun
  for (const group of TEXTURE_GROUPS) {
    if (group.includes(uTex) && group.includes(pTex)) {
      return 0.5;
    }
  }

  return 0.0;
}

/**
 * C6: Evaluasi Derajat Kecocokan Hasil Akhir / Finish (s_i6)
 * Nilai:
 * - 1.0 jika hasil akhir persis sesuai preferensi
 * - 0.5 jika karakteristik berdekatan (matte <-> natural, natural <-> dewy)
 * - 0.0 jika tidak sesuai / tone-up terpisah
 */
export function calculateFinishScore(
  finishPreference: string | null,
  productFinish: string
): number {
  if (!finishPreference) {
    return 1.0;
  }

  const pFinish = (productFinish || '').toLowerCase();
  const uFinish = finishPreference.toLowerCase();

  if (pFinish === uFinish) {
    return 1.0;
  }

  const neighbors = FINISH_NEIGHBORS[uFinish] || [];
  if (neighbors.includes(pFinish)) {
    return 0.5;
  }

  return 0.0;
}

export interface EvaluationResult {
  s_uv: number;
  s_skin: number;
  s_activity: number;
  s_concern: number;
  s_texture: number;
  s_finish: number;
  finalScore: number;
  category: 'highly_recommended' | 'recommended' | 'fairly_suitable' | 'not_suitable';
  isEligible: boolean;
  contributions: {
    uv: number;
    skinType: number;
    activity: number;
    skinConcern: number;
    texture: number;
    finish: number;
  };
}

/**
 * Evaluasi Lengkap 5 Langkah untuk Satu Alternatif Produk Sunscreen (Dual-Mode Dynamic Scoring)
 *
 * - Mode 'routine' (Rekomendasi Produk):
 *   Kriteria aktif: C2 (Jenis Kulit), C3 (Aktivitas), C4 (Masalah Kulit), C5 (Tekstur), C6 (Hasil Akhir)
 *   Total bobot aktif = 0.75. Normalisasi dinamis: weightedSum = rawSum / 0.75.
 *
 * - Mode 'today' (Rekomendasi Hari Ini):
 *   Kriteria aktif: C1 (Proteksi UV cuaca), C2 (Jenis Kulit), C3 (Aktivitas), C4 (Masalah Kulit), C6 (Hasil Akhir)
 *   Total bobot aktif = 0.90. Normalisasi dinamis: weightedSum = rawSum / 0.90.
 */
export function evaluateProduct(
  product: any,
  userSkinCode: string,
  userConcernCodes: string[],
  activity: string,
  texturePreference: string | null,
  finishPreference: string | null,
  targetSpf: number | null,
  targetPa: string | null,
  productSkinLevels: Record<string, number>,
  productConcernStrengths: Record<string, number>,
  mode: 'routine' | 'today' = 'routine'
): EvaluationResult {
  const isRoutine = mode === 'routine';

  // 1. Hitung s_ij untuk kriteria sesuai konteks rekomendasi
  const s_uv = (!isRoutine && targetSpf != null && targetPa != null)
    ? calculateUvProtectionScore(product.spf, product.pa_grade, targetSpf, targetPa, product.pa_is_assumed === true)
    : 0.0;
  const s_skin = calculateSkinTypeScore(userSkinCode, productSkinLevels);
  const s_activity = calculateActivityScore(activity, product);
  const s_concern = calculateSkinConcernScore(userConcernCodes, productConcernStrengths);
  const s_texture = isRoutine
    ? calculateTextureScore(texturePreference, product.texture)
    : 0.0;
  const s_finish = calculateFinishScore(finishPreference, product.finish);

  // 2. Perhitungan Skor Akhir Terbobot Dinamis:
  // Mode Rekomendasi Produk: C2-C6 (sum bobot = 0.75)
  // Mode Hari Ini: C1-C4, C6 (sum bobot = 0.90)
  const activeWeightSum = isRoutine ? ACTIVE_WEIGHT_SUM.routine : ACTIVE_WEIGHT_SUM.today;

  const rawWeightedSum = isRoutine
    ? (WEIGHTS.skinType * s_skin +
       WEIGHTS.activity * s_activity +
       WEIGHTS.skinConcern * s_concern +
       WEIGHTS.texture * s_texture +
       WEIGHTS.finish * s_finish)
    : (WEIGHTS.uv * s_uv +
       WEIGHTS.skinType * s_skin +
       WEIGHTS.activity * s_activity +
       WEIGHTS.skinConcern * s_concern +
       WEIGHTS.finish * s_finish);

  // Normalisasi skor terbobot ke skala 0 - 100
  const normalizedWeightedSum = rawWeightedSum / activeWeightSum;
  const finalScore = Math.round(normalizedWeightedSum * 100);

  // 3. Kategori Kesesuaian (Tabel 4)
  let category: EvaluationResult['category'] = 'not_suitable';
  if (finalScore >= 80) {
    category = 'highly_recommended';
  } else if (finalScore >= 60) {
    category = 'recommended';
  } else if (finalScore >= 40) {
    category = 'fairly_suitable';
  }

  // 4. Seleksi Kelayakan Kandidat: Skor Akhir >= 40 (Kategori Cukup Sesuai ke atas)
  // TIDAK ADA HARD FILTER: Target UV hanya untuk pembobotan skor C1, bukan mengeliminasi produk
  const isEligible = finalScore >= 40;

  // 5. Persentase Kontribusi Relatif K_ij (Persamaan 2 - Total 100% dari kriteria aktif)
  let contributions = {
    uv: 0,
    skinType: 0,
    activity: 0,
    skinConcern: 0,
    texture: 0,
    finish: 0,
  };

  if (rawWeightedSum > 0) {
    if (isRoutine) {
      contributions = {
        uv: 0,
        skinType: Math.round(((WEIGHTS.skinType * s_skin) / rawWeightedSum) * 1000) / 10,
        activity: Math.round(((WEIGHTS.activity * s_activity) / rawWeightedSum) * 1000) / 10,
        skinConcern: Math.round(((WEIGHTS.skinConcern * s_concern) / rawWeightedSum) * 1000) / 10,
        texture: Math.round(((WEIGHTS.texture * s_texture) / rawWeightedSum) * 1000) / 10,
        finish: Math.round(((WEIGHTS.finish * s_finish) / rawWeightedSum) * 1000) / 10,
      };
    } else {
      contributions = {
        uv: Math.round(((WEIGHTS.uv * s_uv) / rawWeightedSum) * 1000) / 10,
        skinType: Math.round(((WEIGHTS.skinType * s_skin) / rawWeightedSum) * 1000) / 10,
        activity: Math.round(((WEIGHTS.activity * s_activity) / rawWeightedSum) * 1000) / 10,
        skinConcern: Math.round(((WEIGHTS.skinConcern * s_concern) / rawWeightedSum) * 1000) / 10,
        texture: 0,
        finish: Math.round(((WEIGHTS.finish * s_finish) / rawWeightedSum) * 1000) / 10,
      };
    }
  }

  return {
    s_uv,
    s_skin,
    s_activity,
    s_concern,
    s_texture,
    s_finish,
    finalScore,
    category,
    isEligible,
    contributions,
  };
}
