-- Migration: Perbaikan Kualitas Data 30 Produk Awal & Ekspansi Dataset ke 50 Produk Terverifikasi BPOM
-- Tanggal: 2026-12-02

BEGIN;

-- ============================================================================
-- BAGIAN 1: STANDARISASI MASTER INGREDIENTS & PEMBERSIHAN TAG NON-INCI
-- ============================================================================

INSERT INTO ingredients (ingredient_code, ingredient_name, category)
VALUES
  ('ascorbic_acid', 'Ascorbic Acid', 'active'),
  ('alpha_arbutin', 'Alpha-Arbutin', 'active'),
  ('bakuchiol', 'Bakuchiol', 'active'),
  ('dipotassium_glycyrrhizate', 'Dipotassium Glycyrrhizate', 'active'),
  ('ectoin', 'Ectoin', 'active'),
  ('lecithin', 'Lecithin', 'active'),
  ('squalane', 'Squalane', 'active'),
  ('benzophenone_4', 'Benzophenone-4', 'uv_filter'),
  ('polysilicone_15', 'Polysilicone-15', 'uv_filter')
ON CONFLICT (ingredient_code) DO NOTHING;

DO $$
DECLARE
  pairs text[][] := ARRAY[
    ARRAY['centella', 'centella_asiatica'],
    ARRAY['green_tea', 'green_tea_extract'],
    ARRAY['improved_hyaluronic_acid', 'hyaluronic_acid'],
    ARRAY['uvinul_t_150', 'ethylhexyl_triazone'],
    ARRAY['mbbt', 'tinosorb_m'],
    ARRAY['flavour', 'fragrance'],
    ARRAY['vitamin_e', 'tocopherol'],
    ARRAY['ceramide', 'ceramide_np'],
    ARRAY['paraben', 'methylparaben'],
    ARRAY['vitamin_c', 'ascorbic_acid']
  ];
  p text[];
  old_id uuid;
  new_id uuid;
BEGIN
  FOREACH p SLICE 1 IN ARRAY pairs LOOP
    SELECT ingredient_id INTO old_id FROM ingredients WHERE ingredient_code = p[1];
    SELECT ingredient_id INTO new_id FROM ingredients WHERE ingredient_code = p[2];
    IF old_id IS NOT NULL AND new_id IS NOT NULL AND old_id <> new_id THEN
      INSERT INTO product_ingredients (product_id, ingredient_id)
      SELECT DISTINCT pi.product_id, new_id
      FROM product_ingredients pi
      WHERE pi.ingredient_id = old_id
      ON CONFLICT DO NOTHING;

      DELETE FROM product_ingredients WHERE ingredient_id = old_id;
      DELETE FROM ingredients WHERE ingredient_id = old_id;
    END IF;
  END LOOP;
END $$;

DELETE FROM product_ingredients
WHERE ingredient_id IN (
  SELECT ingredient_id FROM ingredients
  WHERE ingredient_code IN ('chemical_uv_filters', 'mineral_filter_white_cast', 'pigment_tint', 'pigment_tone_up_ingredients')
);

DELETE FROM ingredients
WHERE ingredient_code IN ('chemical_uv_filters', 'mineral_filter_white_cast', 'pigment_tint', 'pigment_tone_up_ingredients');

-- ============================================================================
-- BAGIAN 2: PERBAIKAN KUALITAS DATA PRODUK EKSISTING (S001-S030)
-- ============================================================================

-- S022 Labore: Non-comedogenic & Non-acnegenic verified
UPDATE products SET is_non_comedogenic = true, updated_at = now() WHERE product_code = 'S022';

-- Sinkronisasi relasi skin_concerns untuk produk non-comedogenic terverifikasi (S007 & S022)
INSERT INTO product_skin_concerns (product_id, skin_concern_id)
SELECT p.product_id, sc.skin_concern_id
FROM products p
JOIN skin_concerns sc ON sc.skin_concern_code = 'acne'
WHERE p.product_code IN ('S007', 'S022')
ON CONFLICT DO NOTHING;

-- S023 Emina Sun Battle SPF30 PA+++: Perbaikan komposisi murni chemical (hapus Zinc Oxide & Titanium Dioxide yang keliru)
DELETE FROM product_ingredients
WHERE product_id = (SELECT product_id FROM products WHERE product_code = 'S023');

INSERT INTO product_ingredients (product_id, ingredient_id)
SELECT p.product_id, i.ingredient_id
FROM products p
JOIN ingredients i ON i.ingredient_code IN (
  'aloe_vera', 'panthenol', 'ethylhexyl_methoxycinnamate', 'dhhb', 'alcohol', 'fragrance', 'phenoxyethanol'
)
WHERE p.product_code = 'S023'
ON CONFLICT DO NOTHING;

-- S011 Skintific 5X Ceramide Serum Sunscreen: Sinkronisasi INCI aktual
DELETE FROM product_ingredients
WHERE product_id = (SELECT product_id FROM products WHERE product_code = 'S011');

INSERT INTO product_ingredients (product_id, ingredient_id)
SELECT p.product_id, i.ingredient_id
FROM products p
JOIN ingredients i ON i.ingredient_code IN (
  '5x_ceramide', 'centella_asiatica', 'hyaluronic_acid', 'allantoin', 'bisabolol', 'ectoin',
  'ethylhexyl_methoxycinnamate', 'ethylhexyl_triazone', 'tinosorb_m', 'tinosorb_s'
)
WHERE p.product_code = 'S011'
ON CONFLICT DO NOTHING;

-- S007 Somethinc Holyshield UV Watery Sunscreen Gel: Sinkronisasi INCI formula terbaru
DELETE FROM product_ingredients
WHERE product_id = (SELECT product_id FROM products WHERE product_code = 'S007');

INSERT INTO product_ingredients (product_id, ingredient_id)
SELECT p.product_id, i.ingredient_id
FROM products p
JOIN ingredients i ON i.ingredient_code IN (
  'allantoin', 'sunflower_sprout', 'tara_spinosa', 'tocopherol',
  'dhhb', 'ethylhexyl_triazone', 'tinosorb_m', 'diethylhexyl_butamido_triazone',
  'fragrance', 'phenoxyethanol'
)
WHERE p.product_code = 'S007'
ON CONFLICT DO NOTHING;

-- ============================================================================
-- BAGIAN 3: PENAMBAHAN 20 PRODUK TERVERIFIKASI BPOM (S031-S050)
-- ============================================================================

INSERT INTO products (
  product_code, brand_name, product_name, bpom_number, spf, pa_grade,
  sunscreen_type, texture, finish, is_water_resistant, is_very_water_resistant,
  is_non_comedogenic, is_oil_free, is_active
)
VALUES
  ('S031', 'Skintific', 'All Day Light Sunscreen Mist SPF 50+ PA++++', 'NA11221700015', 50, 'PA++++', 'chemical', 'mist', 'natural', false, false, false, false, true),
  ('S032', 'Somethinc', 'Holyshield! Sunscreen Shake Mist SPF 46 PA+++', 'NA18211701822', 46, 'PA+++', 'hybrid', 'mist', 'dewy', false, false, false, false, true),
  ('S033', 'Azarine', 'Hydrasoothe Sunscreen Mist SPF 50 PA++++', 'NA18211701892', 50, 'PA++++', 'chemical', 'mist', 'natural', false, false, false, false, true),
  ('S034', 'Nivea', 'Sun Protect & Dry Touch Refreshing Sun Mist SPF 50', 'NC16201700002', 50, 'PA+++', 'chemical', 'spray', 'natural', true, true, false, false, true),
  ('S035', 'Biore', 'UV Aqua Rich Aqua Protect Mist SPF 50+ PA++++', 'NA22241700021', 50, 'PA++++', 'chemical', 'spray', 'dewy', true, true, false, false, true),
  ('S036', 'Skin1004', 'Madagascar Centella Hyalu-Cica Silky-Fit Sun Stick SPF 50+ PA++++', 'NA26231700112', 50, 'PA++++', 'chemical', 'stick', 'natural', true, false, false, false, true),
  ('S037', 'Wardah', 'UV Shield Active Protection Serum SPF 50 PA++++', 'NA18201700047', 50, 'PA++++', 'hybrid', 'serum', 'dewy', true, true, false, false, true),
  ('S038', 'Anessa', 'Perfect UV Sunscreen Mild Milk SPF 50+ PA++++', 'NA22231700024', 50, 'PA++++', 'hybrid', 'milk', 'natural', true, true, false, false, true),
  ('S039', 'Cetaphil', 'Sun SPF 50+ Light Gel', 'NC14241700007', 50, 'PA++++', 'hybrid', 'gel', 'natural', true, true, true, false, true),
  ('S040', 'Bioderma', 'Photoderm Aquafluide SPF 50+', 'NC14231700025', 50, 'PA++++', 'chemical', 'lotion', 'matte', true, false, true, true, true),
  ('S041', 'Banana Boat', 'Simply Protect Aqua Sensitive Sunscreen Lotion SPF 50+ PA++++', 'NA22221700009', 50, 'PA++++', 'chemical', 'lotion', 'natural', false, false, false, true, true),
  ('S042', 'Azarine', 'Calm My Acne Sunscreen Moisturiser SPF 35 PA+++', 'NA18221701938', 35, 'PA+++', 'chemical', 'gel', 'natural', false, false, true, true, true),
  ('S043', 'Azarine', 'Cicamide Barrier Sunscreen Moisturiser SPF 35 PA+++', 'NA18221701937', 35, 'PA+++', 'chemical', 'gel', 'dewy', false, false, false, false, true),
  ('S044', 'NPURE', 'Cica Beat The Sun Matte SPF 50+ PA++++', 'NA18231702192', 50, 'PA++++', 'chemical', 'cream', 'matte', false, false, true, false, true),
  ('S045', 'Wardah', 'UV Shield Essential Gel Sunscreen Serum SPF 35 PA+++', 'NA18201700292', 35, 'PA+++', 'chemical', 'gel', 'natural', false, false, true, true, true),
  ('S046', 'Azarine', 'Hydramax-C Sunscreen Serum SPF 50 PA++++', 'NA18211701919', 50, 'PA++++', 'chemical', 'serum', 'dewy', false, false, false, true, true),
  ('S047', 'Hanasui', 'Collagen Water Sunscreen SPF 50 PA++++', 'NA18221700191', 50, 'PA++++', 'chemical', 'watery', 'dewy', false, false, false, false, true),
  ('S048', 'Biore', 'UV Athlizm Skin Protection Essence SPF 50+ PA++++', 'NA22221700002', 50, 'PA++++', 'chemical', 'serum', 'natural', true, true, false, false, true),
  ('S049', 'Moell', 'Physical Sunscreen SPF 50+ PA++++', 'NA18251700180', 50, 'PA++++', 'physical', 'cream', 'natural', true, true, false, false, true),
  ('S050', 'Beauty of Joseon', 'Relief Sun: Rice + Probiotics SPF 50+ PA++++', 'NA26220100560', 50, 'PA++++', 'chemical', 'cream', 'dewy', false, false, true, false, true)
ON CONFLICT (product_code) DO NOTHING;

-- Relasi product_skin_types untuk S031-S050
WITH skin_map(p_code, st_code) AS (
  VALUES
    ('S031', 'normal'), ('S031', 'oily'), ('S031', 'combination'), ('S031', 'sensitive'),
    ('S032', 'normal'), ('S032', 'dry'), ('S032', 'combination'), ('S032', 'sensitive'),
    ('S033', 'normal'), ('S033', 'oily'), ('S033', 'dry'), ('S033', 'combination'), ('S033', 'sensitive'),
    ('S034', 'normal'), ('S034', 'oily'), ('S034', 'combination'),
    ('S035', 'normal'), ('S035', 'oily'), ('S035', 'combination'),
    ('S036', 'normal'), ('S036', 'oily'), ('S036', 'combination'), ('S036', 'sensitive'),
    ('S037', 'normal'), ('S037', 'oily'), ('S037', 'combination'),
    ('S038', 'normal'), ('S038', 'dry'), ('S038', 'sensitive'),
    ('S039', 'normal'), ('S039', 'oily'), ('S039', 'combination'), ('S039', 'sensitive'),
    ('S040', 'normal'), ('S040', 'oily'), ('S040', 'combination'), ('S040', 'sensitive'),
    ('S041', 'normal'), ('S041', 'dry'), ('S041', 'sensitive'),
    ('S042', 'oily'), ('S042', 'combination'), ('S042', 'sensitive'),
    ('S043', 'normal'), ('S043', 'dry'), ('S043', 'sensitive'),
    ('S044', 'normal'), ('S044', 'oily'), ('S044', 'combination'), ('S044', 'sensitive'),
    ('S045', 'normal'), ('S045', 'oily'), ('S045', 'combination'),
    ('S046', 'normal'), ('S046', 'dry'), ('S046', 'combination'), ('S046', 'sensitive'),
    ('S047', 'normal'), ('S047', 'oily'), ('S047', 'dry'), ('S047', 'combination'),
    ('S048', 'normal'), ('S048', 'oily'), ('S048', 'combination'),
    ('S049', 'normal'), ('S049', 'dry'), ('S049', 'sensitive'),
    ('S050', 'normal'), ('S050', 'dry'), ('S050', 'combination'), ('S050', 'sensitive')
)
INSERT INTO product_skin_types (product_id, skin_type_id)
SELECT p.product_id, st.skin_type_id
FROM skin_map sm
JOIN products p ON p.product_code = sm.p_code
JOIN skin_types st ON st.skin_type_code = sm.st_code
ON CONFLICT DO NOTHING;

-- Relasi product_skin_concerns untuk S031-S050
WITH concern_map(p_code, sc_code) AS (
  VALUES
    ('S037', 'hyperpigmentation'),
    ('S039', 'acne'),
    ('S040', 'acne'),
    ('S042', 'acne'),
    ('S044', 'acne'),
    ('S045', 'acne'), ('S045', 'hyperpigmentation'),
    ('S046', 'hyperpigmentation'),
    ('S050', 'acne'), ('S050', 'hyperpigmentation')
)
INSERT INTO product_skin_concerns (product_id, skin_concern_id)
SELECT p.product_id, sc.skin_concern_id
FROM concern_map cm
JOIN products p ON p.product_code = cm.p_code
JOIN skin_concerns sc ON sc.skin_concern_code = cm.sc_code
ON CONFLICT DO NOTHING;

-- Relasi product_ingredients untuk S031-S050
WITH ing_map(p_code, ing_code) AS (
  VALUES
    -- S031 Skintific Mist
    ('S031', '5x_ceramide'), ('S031', 'centella_asiatica'), ('S031', 'bisabolol'), ('S031', 'aloe_vera'),
    ('S031', 'homosalate'), ('S031', 'ethylhexyl_methoxycinnamate'), ('S031', 'ethylhexyl_salicylate'), ('S031', 'ethylhexyl_triazone'),
    -- S032 Somethinc Shake Mist
    ('S032', 'lecithin'), ('S032', 'avobenzone'), ('S032', 'ethylhexyl_methoxycinnamate'),
    ('S032', 'benzophenone_4'), ('S032', 'octocrylene'), ('S032', 'titanium_dioxide'),
    ('S032', 'fragrance'), ('S032', 'dmdm_hydantoin'), ('S032', 'phenoxyethanol'),
    -- S033 Azarine Hydrasoothe Mist
    ('S033', 'centella_asiatica'), ('S033', 'ceramide_np'), ('S033', 'hyaluronic_acid'), ('S033', 'ectoin'),
    ('S033', 'avobenzone'), ('S033', 'octocrylene'), ('S033', 'phenoxyethanol'),
    -- S034 Nivea Spray
    ('S034', 'glycerin'), ('S034', 'tocopherol'),
    ('S034', 'homosalate'), ('S034', 'octocrylene'), ('S034', 'avobenzone'), ('S034', 'ethylhexyl_salicylate'),
    ('S034', 'tinosorb_s'), ('S034', 'dhhb'), ('S034', 'ethylhexyl_triazone'),
    ('S034', 'alcohol_denat'), ('S034', 'fragrance'),
    -- S035 Biore Aqua Protect Mist
    ('S035', 'squalane'),
    ('S035', 'ethylhexyl_methoxycinnamate'), ('S035', 'dhhb'), ('S035', 'ethylhexyl_triazone'), ('S035', 'polysilicone_15'), ('S035', 'tinosorb_s'),
    ('S035', 'alcohol'), ('S035', 'fragrance'),
    -- S036 Skin1004 Sun Stick
    ('S036', 'centella_asiatica'), ('S036', 'hyaluronic_acid'), ('S036', 'bisabolol'), ('S036', 'tocopheryl_acetate'), ('S036', 'silica'),
    ('S036', 'dhhb'), ('S036', 'ethylhexyl_triazone'), ('S036', 'polysilicone_15'), ('S036', 'tinosorb_s'),
    -- S037 Wardah Active Protection Serum
    ('S037', 'alpha_arbutin'), ('S037', 'bisabolol'), ('S037', 'glycerin'),
    ('S037', 'zinc_oxide'), ('S037', 'ethylhexyl_methoxycinnamate'), ('S037', 'ethylhexyl_salicylate'), ('S037', 'dhhb'), ('S037', 'ethylhexyl_triazone'),
    ('S037', 'phenoxyethanol'), ('S037', 'fragrance'),
    -- S038 Anessa Mild Milk
    ('S038', 'dipotassium_glycyrrhizate'), ('S038', 'hyaluronic_acid'), ('S038', 'glycerin'), ('S038', 'tocopherol'), ('S038', 'silica'),
    ('S038', 'zinc_oxide'), ('S038', 'titanium_dioxide'), ('S038', 'ethylhexyl_triazone'), ('S038', 'dhhb'), ('S038', 'tinosorb_s'),
    -- S039 Cetaphil Sun Light Gel
    ('S039', 'tocopherol'),
    ('S039', 'ethylhexyl_methoxycinnamate'), ('S039', 'dhhb'), ('S039', 'tinosorb_s'), ('S039', 'ethylhexyl_triazone'), ('S039', 'tinosorb_m'), ('S039', 'titanium_dioxide'),
    ('S039', 'alcohol_denat'),
    -- S040 Bioderma Photoderm Aquafluide
    ('S040', 'ectoin'), ('S040', 'glycerin'), ('S040', 'tocopherol'),
    ('S040', 'diethylhexyl_butamido_triazone'), ('S040', 'dhhb'), ('S040', 'tinosorb_s'),
    -- S041 Banana Boat Simply Protect Aqua Sensitive
    ('S041', 'glycerin'), ('S041', 'hyaluronic_acid'), ('S041', 'tocopherol'),
    ('S041', 'homosalate'), ('S041', 'ethylhexyl_salicylate'), ('S041', 'octocrylene'), ('S041', 'avobenzone'),
    ('S041', 'phenoxyethanol'),
    -- S042 Azarine Calm My Acne
    ('S042', 'bakuchiol'), ('S042', 'ectoin'), ('S042', 'bisabolol'), ('S042', 'hyaluronic_acid'), ('S042', 'glycerin'),
    ('S042', 'ethylhexyl_methoxycinnamate'), ('S042', 'avobenzone'), ('S042', 'ethylhexyl_triazone'), ('S042', 'octocrylene'),
    ('S042', 'phenoxyethanol'),
    -- S043 Azarine Cicamide Barrier
    ('S043', '5x_ceramide'), ('S043', 'centella_asiatica'), ('S043', 'squalane'), ('S043', 'ectoin'), ('S043', 'hyaluronic_acid'),
    ('S043', 'ethylhexyl_methoxycinnamate'), ('S043', 'avobenzone'), ('S043', 'ethylhexyl_triazone'), ('S043', 'octocrylene'),
    ('S043', 'phenoxyethanol'),
    -- S044 NPURE Cica Beat The Sun Matte
    ('S044', 'centella_asiatica'), ('S044', 'trehalose'), ('S044', 'silica'), ('S044', 'glycerin'), ('S044', 'lecithin'),
    ('S044', 'avobenzone'), ('S044', 'ethylhexyl_methoxycinnamate'), ('S044', 'octocrylene'), ('S044', 'ethylhexyl_salicylate'), ('S044', 'homosalate'),
    ('S044', 'phenoxyethanol'),
    -- S045 Wardah Essential Gel
    ('S045', 'niacinamide'), ('S045', 'allantoin'), ('S045', 'ascorbic_acid'), ('S045', 'glycerin'),
    ('S045', 'ethylhexyl_methoxycinnamate'), ('S045', 'avobenzone'), ('S045', 'octocrylene'),
    ('S045', 'phenoxyethanol'), ('S045', 'fragrance'),
    -- S046 Azarine Hydramax-C
    ('S046', 'ascorbic_acid'), ('S046', 'hyaluronic_acid'), ('S046', 'ectoin'), ('S046', 'allantoin'), ('S046', 'tocopheryl_acetate'),
    ('S046', 'ethylhexyl_methoxycinnamate'), ('S046', 'avobenzone'), ('S046', 'octocrylene'),
    ('S046', 'phenoxyethanol'),
    -- S047 Hanasui Collagen Water
    ('S047', 'collagen'), ('S047', 'hyaluronic_acid'), ('S047', 'mugwort'), ('S047', 'tocopheryl_acetate'),
    ('S047', 'dhhb'), ('S047', 'ethylhexyl_methoxycinnamate'), ('S047', 'tinosorb_s'), ('S047', 'ethylhexyl_triazone'),
    ('S047', 'alcohol'), ('S047', 'phenoxyethanol'), ('S047', 'fragrance'),
    -- S048 Biore UV Athlizm Essence
    ('S048', 'royal_jelly_extract'), ('S048', 'hyaluronic_acid'), ('S048', 'tocopherol'), ('S048', 'arginine'),
    ('S048', 'ethylhexyl_methoxycinnamate'), ('S048', 'ethylhexyl_triazone'), ('S048', 'dhhb'),
    ('S048', 'alcohol'), ('S048', 'fragrance'), ('S048', 'phenoxyethanol'), ('S048', 'methylparaben'),
    -- S049 Moell Physical Sunscreen
    ('S049', 'ceramide_np'), ('S049', 'dipotassium_glycyrrhizate'), ('S049', 'tocopherol'), ('S049', 'lecithin'),
    ('S049', 'zinc_oxide'),
    -- S050 Beauty of Joseon Relief Sun
    ('S050', 'niacinamide'), ('S050', 'rice_extract'), ('S050', 'fermented_ingredient'), ('S050', 'tocopherol'), ('S050', 'glycerin'),
    ('S050', 'dhhb'), ('S050', 'ethylhexyl_triazone'), ('S050', 'tinosorb_s'), ('S050', 'diethylhexyl_butamido_triazone')
)
INSERT INTO product_ingredients (product_id, ingredient_id)
SELECT p.product_id, i.ingredient_id
FROM ing_map im
JOIN products p ON p.product_code = im.p_code
JOIN ingredients i ON i.ingredient_code = im.ing_code
ON CONFLICT DO NOTHING;

-- Sinkronisasi sequence product_code_seq ke 50
SELECT setval('product_code_seq', 50, true);

COMMIT;
