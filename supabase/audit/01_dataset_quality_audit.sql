-- ============================================================================
-- AUDIT KUALITAS DATASET SUNSCREEN (READ-ONLY)
-- ----------------------------------------------------------------------------
-- Tujuan : Mendeteksi data yang tidak konsisten, tidak lengkap, atau terlalu
--          "murah hati" sehingga membuat skor rekomendasi mudah mencapai 100%.
-- Cara   : Jalankan di Supabase SQL Editor. Skrip ini TIDAK mengubah data.
-- Catatan: Kolom hasil migration 20261218000000 (suitability_level,
--          claim_strength, spf_is_plus, pa_is_assumed) dibaca lewat to_jsonb()
--          sehingga skrip tetap berjalan sebelum maupun sesudah migration.
--
-- Severity:
--   ERROR   -> data salah / bertentangan, wajib diperbaiki
--   WARNING -> data meragukan, perlu diverifikasi ke sumber resmi
--   INFO    -> catatan kualitas, tidak harus diperbaiki
-- ============================================================================

WITH
prod AS (
  SELECT
    p.*,
    to_jsonb(p) AS pj,
    substring(p.product_name FROM '(?i)SPF\s*([0-9]+)')::int AS name_spf,
    (p.product_name ~* 'SPF\s*[0-9]+\s*\+')                AS name_spf_plus,
    upper(substring(p.product_name FROM '(?i)PA\s*(\+{1,4})')) AS name_pa_plus
  FROM public.products p
  WHERE p.is_active
),
ing AS (
  SELECT pi.product_id, i.ingredient_code, i.category::text AS category
  FROM public.product_ingredients pi
  JOIN public.ingredients i USING (ingredient_id)
),
st AS (
  SELECT pst.product_id, s.skin_type_code,
         COALESCE((to_jsonb(pst)->>'suitability_level')::numeric, 1.0) AS suitability_level
  FROM public.product_skin_types pst
  JOIN public.skin_types s USING (skin_type_id)
),
sc AS (
  SELECT psc.product_id, c.skin_concern_code
  FROM public.product_skin_concerns psc
  JOIN public.skin_concerns c USING (skin_concern_id)
),
issues AS (

  -- 1. SPF pada nama produk berbeda dengan kolom spf
  SELECT 'ERROR' sev, 'SPF_NAME_MISMATCH' chk, product_code,
         format('Nama: SPF %s, kolom spf: %s', name_spf, spf) detail
  FROM prod WHERE name_spf IS NOT NULL AND name_spf <> spf

  UNION ALL
  -- 2. PA pada nama produk berbeda dengan kolom pa_grade
  SELECT 'ERROR', 'PA_NAME_MISMATCH', product_code,
         format('Nama: PA%s, kolom pa_grade: %s', name_pa_plus, pa_grade)
  FROM prod
  WHERE name_pa_plus IS NOT NULL
    AND replace(upper(pa_grade), ' ', '') <> 'PA' || name_pa_plus

  UNION ALL
  -- 3. PA tidak tercantum di nama -> nilai pa_grade kemungkinan asumsi
  SELECT 'WARNING', 'PA_ASSUMED', product_code,
         format('Nama produk tidak mencantumkan PA, tetapi pa_grade = %s', pa_grade)
  FROM prod
  WHERE name_pa_plus IS NULL
    AND COALESCE((pj->>'pa_is_assumed')::boolean, false) = false

  UNION ALL
  -- 4. Informasi "50+" hilang karena kolom spf bertipe integer
  SELECT 'INFO', 'SPF_PLUS_LOST', product_code,
         format('Nama "SPF %s+" disimpan sebagai %s', name_spf, spf)
  FROM prod
  WHERE name_spf_plus
    AND COALESCE((pj->>'spf_is_plus')::boolean, false) = false

  UNION ALL
  -- 5. Tipe sunscreen tidak sesuai dengan filter UV yang tercatat
  SELECT 'ERROR', 'TYPE_FILTER_MISMATCH', p.product_code,
         format('Tipe %s, mineral=%s, organik=%s', p.sunscreen_type, f.n_mineral, f.n_organic)
  FROM prod p
  JOIN LATERAL (
    SELECT
      count(*) FILTER (WHERE ingredient_code IN ('zinc_oxide','titanium_dioxide')) n_mineral,
      count(*) FILTER (WHERE category = 'uv_filter'
                         AND ingredient_code NOT IN ('zinc_oxide','titanium_dioxide')) n_organic
    FROM ing WHERE ing.product_id = p.product_id
  ) f ON true
  WHERE (p.sunscreen_type::text = 'physical' AND (f.n_organic > 0 OR f.n_mineral = 0))
     OR (p.sunscreen_type::text = 'chemical' AND f.n_mineral > 0)
     OR (p.sunscreen_type::text = 'hybrid'   AND (f.n_mineral = 0 OR f.n_organic = 0))

  UNION ALL
  -- 6. Produk tanpa filter UV sama sekali
  SELECT 'ERROR', 'NO_UV_FILTER', p.product_code, 'Tidak ada ingredient kategori uv_filter'
  FROM prod p
  WHERE NOT EXISTS (SELECT 1 FROM ing WHERE ing.product_id = p.product_id AND ing.category = 'uv_filter')

  UNION ALL
  -- 7. Produk tanpa relasi jenis kulit
  SELECT 'ERROR', 'NO_SKIN_TYPE', p.product_code, 'Tidak ada relasi product_skin_types'
  FROM prod p
  WHERE NOT EXISTS (SELECT 1 FROM st WHERE st.product_id = p.product_id)

  UNION ALL
  -- 8. Very water resistant tetapi tidak water resistant
  SELECT 'ERROR', 'VWR_WITHOUT_WR', product_code,
         'is_very_water_resistant = true tetapi is_water_resistant = false'
  FROM prod WHERE is_very_water_resistant AND NOT is_water_resistant

  UNION ALL
  -- 9. Klaim jenis kulit terlalu luas (>= 4 jenis) dengan bobot penuh (1.0) -> C2 hampir selalu 1.0
  SELECT 'WARNING', 'GENERIC_SKIN_CLAIM', p.product_code,
         format('%s jenis kulit (max level %s): %s',
                count(*), max(st.suitability_level),
                string_agg(st.skin_type_code, ', ' ORDER BY st.skin_type_code))
  FROM prod p JOIN st ON st.product_id = p.product_id
  GROUP BY p.product_code
  HAVING count(*) >= 4 AND max(st.suitability_level) >= 1.0

  UNION ALL
  -- 10. Label hiperpigmentasi tanpa bukti bahan pencerah & tanpa klaim di nama
  SELECT 'WARNING', 'CONCERN_NO_EVIDENCE', p.product_code,
         'hyperpigmentation: tidak ada bahan pencerah & tidak ada klaim di nama'
  FROM prod p JOIN sc ON sc.product_id = p.product_id AND sc.skin_concern_code = 'hyperpigmentation'
  WHERE (p.brand_name || ' ' || p.product_name) !~* '(dark spot|whitening|bright|tone.?up|vitamin c|hydramax-c)'
    AND NOT EXISTS (
      SELECT 1 FROM ing WHERE ing.product_id = p.product_id
        AND ing.ingredient_code IN ('niacinamide','alpha_arbutin','tranexamic_acid',
                                    'ascorbic_acid','licorice_extract','melasyl'))

  UNION ALL
  -- 11. Label jerawat tanpa bukti (bukan non-comedogenic/oil-free, tanpa bahan anti-jerawat)
  SELECT 'WARNING', 'CONCERN_NO_EVIDENCE', p.product_code,
         'acne: tidak non-comedogenic/oil-free & tidak ada bahan anti-jerawat'
  FROM prod p JOIN sc ON sc.product_id = p.product_id AND sc.skin_concern_code = 'acne'
  WHERE NOT p.is_non_comedogenic AND NOT p.is_oil_free
    AND (p.brand_name || ' ' || p.product_name) !~* '(acne|jerawat|blemish)'
    AND NOT EXISTS (
      SELECT 1 FROM ing WHERE ing.product_id = p.product_id
        AND ing.ingredient_code IN ('salicylic_acid','niacinamide','bakuchiol'))

  UNION ALL
  -- 12. Ada bukti bahan pencerah tetapi tidak dilabeli hiperpigmentasi (inkonsisten)
  SELECT 'INFO', 'EVIDENCE_NO_CONCERN', p.product_code,
         'Mengandung bahan pencerah tetapi tidak berlabel hyperpigmentation'
  FROM prod p
  WHERE EXISTS (SELECT 1 FROM ing WHERE ing.product_id = p.product_id
                  AND ing.ingredient_code IN ('niacinamide','alpha_arbutin','tranexamic_acid',
                                              'ascorbic_acid','licorice_extract','melasyl'))
    AND NOT EXISTS (SELECT 1 FROM sc WHERE sc.product_id = p.product_id
                      AND sc.skin_concern_code = 'hyperpigmentation')

  UNION ALL
  -- 13. Ingredient berupa nama dagang / istilah marketing (bukan INCI)
  SELECT 'WARNING', 'NON_INCI_INGREDIENT', i.ingredient_code,
         format('Dipakai %s produk; ganti dengan nama INCI', count(pi.product_id))
  FROM public.ingredients i
  LEFT JOIN public.product_ingredients pi USING (ingredient_id)
  WHERE i.ingredient_code IN ('aquafused_technology','avotriplex_technology','microbiome_technology',
                              'intelligent_dna_guardian','skinboostdna','bera_mineral','sebum_absorber',
                              'fermented_ingredient','peptide_complex','fine_strobe_pearl','melasyl',
                              '5x_ceramide')
  GROUP BY i.ingredient_code

  UNION ALL
  -- 14. Ingredient di master yang tidak dipakai produk mana pun
  SELECT 'INFO', 'ORPHAN_INGREDIENT', i.ingredient_code, 'Tidak dipakai produk mana pun'
  FROM public.ingredients i
  WHERE NOT EXISTS (SELECT 1 FROM public.product_ingredients pi WHERE pi.ingredient_id = i.ingredient_id)

  UNION ALL
  -- 15. Nomor BPOM ganda
  SELECT 'ERROR', 'DUPLICATE_BPOM', string_agg(product_code, ', '), bpom_number
  FROM prod GROUP BY bpom_number HAVING count(*) > 1
)
SELECT sev AS severity, chk AS check_name, product_code AS object, detail
FROM issues
ORDER BY CASE sev WHEN 'ERROR' THEN 1 WHEN 'WARNING' THEN 2 ELSE 3 END, chk, object;
