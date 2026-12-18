-- ============================================================================
-- Migration: Klaim Bertingkat (Graded Claims) untuk Mengurangi Saturasi Skor 100%
-- Tanggal  : 2026-12-18
-- ----------------------------------------------------------------------------
-- Latar belakang (hasil supabase/audit/02_score_saturation_simulation.sql):
--   Relasi produk-jenis kulit dan produk-masalah kulit bersifat biner (ada/tidak).
--   Akibatnya klaim generik "untuk semua jenis kulit" dinilai sama kuat dengan klaim
--   spesifik, dan label masalah kulit tanpa bukti dinilai sama dengan klaim resmi.
--   Pada skenario umum (kulit normal, indoor, tanpa preferensi) 46 dari 50 produk
--   mendapat skor 100 dan seri di peringkat teratas.
--
-- Perubahan:
--   1. products              : + spf_is_plus, + pa_is_assumed
--   2. product_skin_types    : + suitability_level (0-1), + claim_source
--   3. product_skin_concerns : + claim_strength (0-1), + claim_source
--      dan sinkronisasi label masalah kulit berbasis bukti yang konsisten.
--
-- PENTING: Deploy edge function get_sunscreen_recommendation versi terbaru SETELAH
-- migration ini dijalankan. Versi baru membaca kolom suitability_level dan
-- claim_strength, dan tidak lagi memakai flag non-comedogenic/oil-free secara
-- langsung untuk masalah jerawat (sudah dipindah menjadi data di langkah 3).
--
-- Nilai yang diisi di sini adalah BASELINE berbasis aturan yang transparan.
-- Ganti per baris dengan nilai terverifikasi (claim_source = 'official') bila
-- sudah memiliki bukti resmi dari produsen.
-- ============================================================================

BEGIN;

-- ============================================================================
-- BAGIAN 0: CADANGAN
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.backup_products_20261218 AS
SELECT *, now() AS backup_created_at FROM public.products;
ALTER TABLE public.backup_products_20261218 ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.backup_product_skin_types_20261218 AS
SELECT *, now() AS backup_created_at FROM public.product_skin_types;
ALTER TABLE public.backup_product_skin_types_20261218 ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.backup_product_skin_concerns_20261218 AS
SELECT *, now() AS backup_created_at FROM public.product_skin_concerns;
ALTER TABLE public.backup_product_skin_concerns_20261218 ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- BAGIAN 1: AKURASI SPF & PA
-- ============================================================================
ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS spf_is_plus   boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS pa_is_assumed boolean NOT NULL DEFAULT false;

COMMENT ON COLUMN public.products.spf_is_plus   IS 'true jika label resmi SPF memakai tanda plus (mis. SPF 50+), karena kolom spf bertipe integer.';
COMMENT ON COLUMN public.products.pa_is_assumed IS 'true jika PA tidak tercantum pada label/nama produk sehingga pa_grade merupakan asumsi.';

UPDATE public.products
SET spf_is_plus   = (product_name ~* 'SPF\s*[0-9]+\s*\+'),
    pa_is_assumed = (product_name !~* 'PA\s*\+'),
    updated_at    = now()
WHERE product_id IS NOT NULL;

-- ============================================================================
-- BAGIAN 2: TINGKAT KECOCOKAN JENIS KULIT
-- ----------------------------------------------------------------------------
-- Aturan spesifisitas klaim:
--   <= 2 jenis kulit -> 1.00 (klaim sangat spesifik/tertarget)
--      3 jenis kulit -> 0.90 (klaim cukup luas)
--      4 jenis kulit -> 0.80 (klaim luas)
--   >= 5 jenis kulit -> 0.70 (klaim generik "semua jenis kulit")
-- ============================================================================
ALTER TABLE public.product_skin_types
  ADD COLUMN IF NOT EXISTS suitability_level numeric(3,2) NOT NULL DEFAULT 1.00,
  ADD COLUMN IF NOT EXISTS claim_source varchar(20) NOT NULL DEFAULT 'unverified';

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'product_skin_types_suitability_level_check') THEN
    ALTER TABLE public.product_skin_types
      ADD CONSTRAINT product_skin_types_suitability_level_check
      CHECK (suitability_level > 0 AND suitability_level <= 1);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'product_skin_types_claim_source_check') THEN
    ALTER TABLE public.product_skin_types
      ADD CONSTRAINT product_skin_types_claim_source_check
      CHECK (claim_source IN ('official', 'retailer', 'heuristic', 'unverified'));
  END IF;
END $$;

COMMENT ON COLUMN public.product_skin_types.suitability_level IS 'Kekuatan klaim kecocokan produk untuk jenis kulit ini (0-1). Klaim spesifik bernilai lebih tinggi dari klaim generik.';
COMMENT ON COLUMN public.product_skin_types.claim_source      IS 'Asal nilai: official (produsen), retailer, heuristic (aturan otomatis), unverified.';

WITH cnt AS (
  SELECT product_id, count(*) AS n
  FROM public.product_skin_types
  GROUP BY product_id
)
UPDATE public.product_skin_types pst
SET suitability_level = CASE WHEN cnt.n >= 5 THEN 0.70
                             WHEN cnt.n = 4  THEN 0.80
                             WHEN cnt.n = 3  THEN 0.90
                             ELSE 1.00 END,
    claim_source = 'heuristic'
FROM cnt
WHERE cnt.product_id = pst.product_id
  AND pst.claim_source IN ('unverified', 'heuristic');   -- jangan timpa nilai terverifikasi

-- ============================================================================
-- BAGIAN 3: KEKUATAN KLAIM MASALAH KULIT
-- ----------------------------------------------------------------------------
-- Kekuatan ditentukan oleh BUKTI, bukan sekadar keberadaan label:
--   1.00 official     : klaim eksplisit pada nama/brand produk
--   0.85 ingredient   : mengandung bahan aktif yang relevan
--   0.70 formula_flag : (jerawat) hanya karena non-comedogenic / oil-free
--   0.60 unverified   : label ada tetapi tanpa bukti pendukung
-- Baris baru ditambahkan bila bukti ada tetapi label belum ada (konsistensi).
-- ============================================================================
ALTER TABLE public.product_skin_concerns
  ADD COLUMN IF NOT EXISTS claim_strength numeric(3,2) NOT NULL DEFAULT 1.00,
  ADD COLUMN IF NOT EXISTS claim_source varchar(20) NOT NULL DEFAULT 'unverified';

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'product_skin_concerns_claim_strength_check') THEN
    ALTER TABLE public.product_skin_concerns
      ADD CONSTRAINT product_skin_concerns_claim_strength_check
      CHECK (claim_strength > 0 AND claim_strength <= 1);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'product_skin_concerns_claim_source_check') THEN
    ALTER TABLE public.product_skin_concerns
      ADD CONSTRAINT product_skin_concerns_claim_source_check
      CHECK (claim_source IN ('official', 'ingredient', 'formula_flag', 'unverified'));
  END IF;
END $$;

COMMENT ON COLUMN public.product_skin_concerns.claim_strength IS 'Kekuatan bukti bahwa produk membantu masalah kulit ini (0-1).';
COMMENT ON COLUMN public.product_skin_concerns.claim_source   IS 'Asal bukti: official (klaim produsen), ingredient (bahan aktif), formula_flag (non-comedogenic/oil-free), unverified.';

WITH prod AS (
  SELECT
    p.product_id,
    p.brand_name || ' ' || p.product_name AS full_name,
    (p.is_non_comedogenic OR p.is_oil_free) AS acne_flag,
    EXISTS (
      SELECT 1 FROM public.product_ingredients pi
      JOIN public.ingredients i USING (ingredient_id)
      WHERE pi.product_id = p.product_id
        AND i.ingredient_code IN ('salicylic_acid', 'niacinamide', 'bakuchiol')
    ) AS acne_active,
    EXISTS (
      SELECT 1 FROM public.product_ingredients pi
      JOIN public.ingredients i USING (ingredient_id)
      WHERE pi.product_id = p.product_id
        AND i.ingredient_code IN ('niacinamide', 'alpha_arbutin', 'tranexamic_acid',
                                  'ascorbic_acid', 'licorice_extract', 'melasyl')
    ) AS bright_active
  FROM public.products p
),
labels AS (
  SELECT psc.product_id, sc.skin_concern_code
  FROM public.product_skin_concerns psc
  JOIN public.skin_concerns sc USING (skin_concern_id)
),
acne AS (
  SELECT
    pr.product_id,
    'acne'::text AS concern_code,
    CASE WHEN pr.full_name ~* '(acne|jerawat|blemish)' THEN 1.00
         WHEN pr.acne_active THEN 0.85
         WHEN pr.acne_flag   THEN 0.70
         ELSE 0.60 END AS strength,
    CASE WHEN pr.full_name ~* '(acne|jerawat|blemish)' THEN 'official'
         WHEN pr.acne_active THEN 'ingredient'
         WHEN pr.acne_flag   THEN 'formula_flag'
         ELSE 'unverified' END AS source
  FROM prod pr
  WHERE pr.full_name ~* '(acne|jerawat|blemish)'
     OR pr.acne_active OR pr.acne_flag
     OR EXISTS (SELECT 1 FROM labels l WHERE l.product_id = pr.product_id AND l.skin_concern_code = 'acne')
),
hyper AS (
  SELECT
    pr.product_id,
    'hyperpigmentation'::text AS concern_code,
    CASE WHEN pr.full_name ~* '(dark spot|whitening|bright|tone.?up|vitamin c|hydramax-c)' THEN 1.00
         WHEN pr.bright_active THEN 0.85
         ELSE 0.60 END AS strength,
    CASE WHEN pr.full_name ~* '(dark spot|whitening|bright|tone.?up|vitamin c|hydramax-c)' THEN 'official'
         WHEN pr.bright_active THEN 'ingredient'
         ELSE 'unverified' END AS source
  FROM prod pr
  WHERE pr.full_name ~* '(dark spot|whitening|bright|tone.?up|vitamin c|hydramax-c)'
     OR pr.bright_active
     OR EXISTS (SELECT 1 FROM labels l WHERE l.product_id = pr.product_id AND l.skin_concern_code = 'hyperpigmentation')
),
evidence AS (
  SELECT * FROM acne
  UNION ALL
  SELECT * FROM hyper
)
-- 3a & 3b. Sinkronkan label berbasis bukti (update yang ada + tambah yang belum tercatat)
INSERT INTO public.product_skin_concerns (product_id, skin_concern_id, claim_strength, claim_source)
SELECT e.product_id, sc.skin_concern_id, e.strength, e.source
FROM evidence e
JOIN public.skin_concerns sc ON sc.skin_concern_code = e.concern_code
ON CONFLICT (product_id, skin_concern_id) DO UPDATE
SET claim_strength = EXCLUDED.claim_strength,
    claim_source   = EXCLUDED.claim_source;

COMMIT;

-- ============================================================================
-- ROLLBACK MANUAL (jika suatu saat ingin kembali ke kondisi sebelum migration):
--   PENTING: Redeploy Edge Function get_sunscreen_recommendation ke versi
--   sebelumnya LEBIH DULU sebelum menjalankan SQL rollback ini, agar query
--   Edge Function tidak error mencari kolom yang sudah dihapus.
--
--   BEGIN;
--   DELETE FROM public.product_skin_concerns psc
--   WHERE psc.product_id IN (SELECT product_id FROM public.backup_products_20261218)
--     AND NOT EXISTS (
--       SELECT 1 FROM public.backup_product_skin_concerns_20261218 b
--       WHERE b.product_id = psc.product_id AND b.skin_concern_id = psc.skin_concern_id
--     );
--
--   INSERT INTO public.product_skin_concerns (product_id, skin_concern_id)
--   SELECT product_id, skin_concern_id
--   FROM public.backup_product_skin_concerns_20261218
--   ON CONFLICT (product_id, skin_concern_id) DO NOTHING;
--
--   ALTER TABLE public.product_skin_concerns DROP COLUMN IF EXISTS claim_strength, DROP COLUMN IF EXISTS claim_source;
--   ALTER TABLE public.product_skin_types    DROP COLUMN IF EXISTS suitability_level, DROP COLUMN IF EXISTS claim_source;
--   ALTER TABLE public.products              DROP COLUMN IF EXISTS spf_is_plus, DROP COLUMN IF EXISTS pa_is_assumed;
--   DELETE FROM supabase_migrations.schema_migrations WHERE name LIKE 'graded_claims_%' OR name LIKE 'test_%';
--   COMMIT;
-- ============================================================================
