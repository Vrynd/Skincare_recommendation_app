-- Migration: Koreksi Atribut Dataset Terverifikasi Bukti Resmi Produsen/Varian (Tahap 1)
-- Tanggal: 2026-12-02
-- Referensi Audit: docs/CHANGELOG_KOREKSI_DATASET.md
-- Cadangan JSON Pra-Koreksi: docs/backup_dataset_50_produk_pre_koreksi.json

BEGIN;

-- ============================================================================
-- BAGIAN 0: CADANGAN SNAPSHOT PRA-KOREKSI DI DATABASE
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.backup_products_20261202_pre_koreksi AS
SELECT *, now() AS backup_created_at
FROM public.products;

CREATE TABLE IF NOT EXISTS public.backup_product_skin_types_20261202 AS
SELECT *, now() AS backup_created_at
FROM public.product_skin_types;

CREATE TABLE IF NOT EXISTS public.backup_product_ingredients_20261202 AS
SELECT *, now() AS backup_created_at
FROM public.product_ingredients;

-- ============================================================================
-- BAGIAN 1: KOREKSI ATRIBUT PRODUK TERVERIFIKASI (S002, S004, S019, S038)
-- ============================================================================

-- S002: Azarine Hydrasoothe Sunscreen Gel SPF45 PA++++ (NA18221701516)
UPDATE public.products
SET is_non_comedogenic = true,
    updated_at = now()
WHERE product_code = 'S002';

-- S004: Biore UV Aqua Rich Watery Essence SPF50+ PA++++ (NA54211700001)
UPDATE public.products
SET is_non_comedogenic = true,
    updated_at = now()
WHERE product_code = 'S004';

-- S019: Anessa Perfect UV Sunscreen Skincare Milk SPF50+ PA++++ (NA22231700025)
-- Bukti resmi Anessa Indonesia: Non-comedogenic dan finish Velvet Matte
UPDATE public.products
SET is_non_comedogenic = true,
    finish = 'matte'::public.finish_type_enum,
    updated_at = now()
WHERE product_code = 'S019';

-- S038: Anessa Perfect UV Sunscreen Mild Milk SPF 50+ PA++++ (NA22231700024)
UPDATE public.products
SET is_non_comedogenic = true,
    updated_at = now()
WHERE product_code = 'S038';

-- ============================================================================
-- BAGIAN 2: PERLUASAN PEMETAAN JENIS KULIT S006 (ERHA ACTIVE LIGHT)
-- ============================================================================

-- S006: ERHA Perfect Shield Active Light Sunscreen SPF50+ PA++++ (NA18231701684)
-- Bukti resmi erhastore.co.id: "Untuk semua jenis kulit / For all skin types" (+dry, +sensitive)
INSERT INTO public.product_skin_types (product_id, skin_type_id)
SELECT p.product_id, st.skin_type_id
FROM public.products p
JOIN public.skin_types st ON st.skin_type_code IN ('dry', 'sensitive')
WHERE p.product_code = 'S006'
ON CONFLICT DO NOTHING;

-- ============================================================================
-- BAGIAN 3: KOREKSI NOMENKLATUR KANDUNGAN S039 (CETAPHIL SUN LIGHT GEL)
-- ============================================================================

-- S039: Cetaphil Sun SPF 50+ Light Gel (NC14241700007)
-- Bukti INCI lokal Watsons dengan nomor sama mencantumkan 'Alcohol', bukan 'Alcohol Denat.'
DELETE FROM public.product_ingredients
WHERE product_id = (SELECT product_id FROM public.products WHERE product_code = 'S039')
  AND ingredient_id = (SELECT ingredient_id FROM public.ingredients WHERE ingredient_code = 'alcohol_denat');

INSERT INTO public.product_ingredients (product_id, ingredient_id)
SELECT p.product_id, i.ingredient_id
FROM public.products p
JOIN public.ingredients i ON i.ingredient_code = 'alcohol'
WHERE p.product_code = 'S039'
ON CONFLICT DO NOTHING;

COMMIT;
