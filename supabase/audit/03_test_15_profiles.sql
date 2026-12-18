-- ============================================================================
-- UJI KOMPARASI 15 PROFIL PENGGUNA BERBEDA (READ-ONLY)
-- ----------------------------------------------------------------------------
-- Menguji 15 profil beragam (5 jenis kulit, 5 aktivitas, kombinasi masalah kulit,
-- preferensi tekstur/finish kosong maupun spesifik, mode routine & today dengan
-- UV indeks bervariasi) untuk membandingkan:
--   - BEFORE : kondisi dataset & rumus saat ini (biner)
--   - AFTER  : aturan migration 20261218000000 + scoring.ts baru (bertingkat)
-- ============================================================================

WITH
profiles(pid, label, mode, uv_index, skin, concerns, activity, tex_pref, fin_pref) AS (
  VALUES
    ( 1, 'Normal | Indoor | Tanpa preferensi',                 'routine',  0.0, 'normal',      ARRAY[]::text[],                     'indoor',          NULL,     NULL),
    ( 2, 'Oily | Indoor | Acne | Tanpa pref',                  'routine',  0.0, 'oily',        ARRAY['acne'],                       'indoor',          NULL,     NULL),
    ( 3, 'Dry | Indoor | Kusam | Cream / Dewy',                'routine',  0.0, 'dry',         ARRAY['hyperpigmentation'],          'indoor',          'cream',  'dewy'),
    ( 4, 'Sensitive | Indoor | Acne+Kusam | Gel / Natural',    'routine',  0.0, 'sensitive',   ARRAY['acne','hyperpigmentation'],   'indoor',          'gel',    'natural'),
    ( 5, 'Combination | Outdoor Ringan | Acne | Serum / Matte','routine',  0.0, 'combination', ARRAY['acne'],                       'outdoor_light',   'serum',  'matte'),
    ( 6, 'Oily | Outdoor Intens | Acne | Watery / Matte',      'routine',  0.0, 'oily',        ARRAY['acne'],                       'outdoor_intense', 'watery', 'matte'),
    ( 7, 'Normal | Berenang | Tanpa masalah | Milk / Natural', 'routine',  0.0, 'normal',      ARRAY[]::text[],                     'swim',            'milk',   'natural'),
    ( 8, 'Dry | Sport | Kusam | Stick / Natural',              'routine',  0.0, 'dry',         ARRAY['hyperpigmentation'],          'sport',           'stick',  'natural'),
    ( 9, 'Combination | Indoor | Kusam | Cream / Tone-Up',     'routine',  0.0, 'combination', ARRAY['hyperpigmentation'],          'indoor',          'cream',  'tone_up'),
    (10, 'Sensitive | Outdoor Ringan | Tanpa pref',            'routine',  0.0, 'sensitive',   ARRAY[]::text[],                     'outdoor_light',   NULL,     NULL),
    (11, 'Normal | Today UV 4 (Sedang) | Indoor | Tanpa pref', 'today',    4.0, 'normal',      ARRAY[]::text[],                     'indoor',          NULL,     NULL),
    (12, 'Oily | Today UV 7 (Tinggi) | Outdoor | Acne | Matte','today',    7.0, 'oily',        ARRAY['acne'],                       'outdoor_intense', NULL,     'matte'),
    (13, 'Dry | Today UV 9 (Sgt Tinggi) | Light | Kusam | Dewy','today',   9.0, 'dry',         ARRAY['hyperpigmentation'],          'outdoor_light',   NULL,     'dewy'),
    (14, 'Sensitive | Today UV 11 (Ekstrem) | Sport | Tanpa pref','today',11.0, 'sensitive',   ARRAY[]::text[],                     'sport',           NULL,     NULL),
    (15, 'Combination | Today UV 8 | Swim | Acne+Kusam | Nat', 'today',    8.0, 'combination', ARRAY['acne','hyperpigmentation'],   'swim',            NULL,     'natural')
),
prod AS (
  SELECT
    p.product_id,
    p.product_code,
    p.brand_name || ' ' || p.product_name AS full_name,
    p.spf,
    p.pa_grade,
    p.texture::text AS texture,
    p.finish::text AS finish,
    p.is_water_resistant wr,
    p.is_very_water_resistant vwr,
    p.is_non_comedogenic nc,
    p.is_oil_free oilfree,
    (p.product_name !~* 'PA\s*\+') AS pa_assumed,
    CASE upper(replace(p.pa_grade, ' ', ''))
      WHEN 'PA++++' THEN 4 WHEN 'PA+++' THEN 3 WHEN 'PA++' THEN 2 WHEN 'PA+' THEN 1 ELSE 0
    END AS pa_num,
    EXISTS (
      SELECT 1 FROM public.product_ingredients pi JOIN public.ingredients i USING (ingredient_id)
      WHERE pi.product_id = p.product_id AND i.ingredient_code IN ('salicylic_acid','niacinamide','bakuchiol')
    ) AS acne_active,
    EXISTS (
      SELECT 1 FROM public.product_ingredients pi JOIN public.ingredients i USING (ingredient_id)
      WHERE pi.product_id = p.product_id AND i.ingredient_code IN ('niacinamide','alpha_arbutin','tranexamic_acid','ascorbic_acid','licorice_extract','melasyl')
    ) AS bright_active
  FROM public.products p
  WHERE p.is_active
),
st_cnt AS (
  SELECT product_id, count(*) n FROM public.product_skin_types GROUP BY product_id
),
pst AS (
  SELECT x.product_id, s.skin_type_code,
         CASE WHEN c.n >= 5 THEN 0.70 WHEN c.n = 4 THEN 0.80 WHEN c.n = 3 THEN 0.90 ELSE 1.00 END AS new_lvl
  FROM public.product_skin_types x
  JOIN public.skin_types s USING (skin_type_id)
  JOIN st_cnt c USING (product_id)
),
old_sc AS (
  SELECT x.product_id, c.skin_concern_code
  FROM public.product_skin_concerns x JOIN public.skin_concerns c USING (skin_concern_id)
),
new_sc AS (
  SELECT pr.product_id, 'acne'::text AS code,
    CASE WHEN pr.full_name ~* '(acne|jerawat|blemish)' THEN 1.00
         WHEN pr.acne_active THEN 0.85
         WHEN (pr.nc OR pr.oilfree) THEN 0.70
         ELSE 0.60 END AS strength
  FROM prod pr
  WHERE pr.full_name ~* '(acne|jerawat|blemish)' OR pr.acne_active OR pr.nc OR pr.oilfree
     OR EXISTS (SELECT 1 FROM old_sc o WHERE o.product_id = pr.product_id AND o.skin_concern_code = 'acne')
  UNION ALL
  SELECT pr.product_id, 'hyperpigmentation'::text,
    CASE WHEN pr.full_name ~* '(dark spot|whitening|bright|tone.?up|vitamin c|hydramax-c)' THEN 1.00
         WHEN pr.bright_active THEN 0.85
         ELSE 0.60 END
  FROM prod pr
  WHERE pr.full_name ~* '(dark spot|whitening|bright|tone.?up|vitamin c|hydramax-c)' OR pr.bright_active
     OR EXISTS (SELECT 1 FROM old_sc o WHERE o.product_id = pr.product_id AND o.skin_concern_code = 'hyperpigmentation')
),
eval AS (
  SELECT
    pf.*,
    pr.product_code,
    -- C1 target & skor (today only)
    CASE WHEN pf.mode = 'today' THEN
      (CASE WHEN pr.spf >= (CASE WHEN pf.uv_index < 6 THEN 30 ELSE 50 END) THEN 0.5 ELSE 0.0 END) +
      (CASE WHEN pr.pa_num >= (CASE WHEN pf.uv_index < 8 THEN 3 ELSE 4 END) THEN 0.5 ELSE 0.0 END)
    ELSE 0.0 END AS c1_old,
    CASE WHEN pf.mode = 'today' THEN
      (CASE WHEN pr.spf >= (CASE WHEN pf.uv_index < 6 THEN 30 ELSE 50 END) THEN 0.5 ELSE 0.0 END) +
      (CASE WHEN pr.pa_num >= (CASE WHEN pf.uv_index < 8 THEN 3 ELSE 4 END) THEN (CASE WHEN pr.pa_assumed THEN 0.25 ELSE 0.5 END) ELSE 0.0 END)
    ELSE 0.0 END AS c1_new,
    -- C2 skin type
    CASE WHEN EXISTS (SELECT 1 FROM pst WHERE pst.product_id = pr.product_id AND pst.skin_type_code = pf.skin) THEN 1.0
         WHEN pf.skin = 'normal' OR EXISTS (SELECT 1 FROM pst WHERE pst.product_id = pr.product_id AND pst.skin_type_code = 'normal') THEN 0.6
         ELSE 0.0 END AS c2_old,
    COALESCE(
      (SELECT pst.new_lvl FROM pst WHERE pst.product_id = pr.product_id AND pst.skin_type_code = pf.skin),
      CASE WHEN pf.skin = 'normal' OR EXISTS (SELECT 1 FROM pst WHERE pst.product_id = pr.product_id AND pst.skin_type_code = 'normal')
           THEN LEAST(0.6, COALESCE((SELECT pst.new_lvl FROM pst WHERE pst.product_id = pr.product_id AND pst.skin_type_code = 'normal'), 0.6))
           ELSE 0.0 END
    ) AS c2_new,
    -- C3 activity
    CASE pf.activity
      WHEN 'indoor'          THEN 1.0
      WHEN 'outdoor_light'   THEN CASE WHEN pr.wr OR pr.vwr THEN 1.0 ELSE 0.5 END
      WHEN 'outdoor_intense' THEN CASE WHEN pr.wr OR pr.vwr THEN 1.0 ELSE 0.0 END
      WHEN 'sport'           THEN CASE WHEN pr.wr OR pr.vwr THEN 1.0 ELSE 0.0 END
      WHEN 'swim'            THEN CASE WHEN pr.vwr THEN 1.0 WHEN pr.wr THEN 0.5 ELSE 0.0 END
    END AS c3,
    -- C4 skin concerns
    CASE WHEN array_length(pf.concerns, 1) IS NULL THEN 1.0
         ELSE (
           WITH m AS (
             SELECT count(*) FILTER (
               WHERE EXISTS (SELECT 1 FROM old_sc o WHERE o.product_id = pr.product_id AND o.skin_concern_code = u)
                  OR (u = 'acne' AND (pr.nc OR pr.oilfree))
             ) hits, count(*) tot
             FROM unnest(pf.concerns) u
           )
           SELECT CASE WHEN hits = tot THEN 1.0 WHEN hits > 0 THEN 0.5 ELSE 0.0 END FROM m
         ) END AS c4_old,
    CASE WHEN array_length(pf.concerns, 1) IS NULL THEN 1.0
         ELSE (
           SELECT round(avg(COALESCE((SELECT n.strength FROM new_sc n WHERE n.product_id = pr.product_id AND n.code = u), 0.0)), 2)
           FROM unnest(pf.concerns) u
         ) END AS c4_new,
    -- C5 texture (routine only)
    CASE WHEN pf.mode <> 'routine' THEN 0.0
         WHEN pf.tex_pref IS NULL OR pr.texture = pf.tex_pref THEN 1.0
         WHEN (pf.tex_pref IN ('gel','serum','watery') AND pr.texture IN ('gel','serum','watery'))
           OR (pf.tex_pref IN ('cream','lotion','milk') AND pr.texture IN ('cream','lotion','milk'))
           OR (pf.tex_pref IN ('spray','mist') AND pr.texture IN ('spray','mist')) THEN 0.5
         ELSE 0.0 END AS c5,
    -- C6 finish
    CASE WHEN pf.fin_pref IS NULL OR pr.finish = pf.fin_pref THEN 1.0
         WHEN (pf.fin_pref = 'matte' AND pr.finish = 'natural')
           OR (pf.fin_pref = 'natural' AND pr.finish IN ('matte','dewy'))
           OR (pf.fin_pref = 'dewy' AND pr.finish = 'natural') THEN 0.5
         ELSE 0.0 END AS c6
  FROM profiles pf CROSS JOIN prod pr
),
scores AS (
  SELECT *,
    CASE WHEN mode = 'routine'
      THEN round(((0.25*c2_old + 0.20*c3 + 0.10*c4_old + 0.10*c5 + 0.10*c6) / 0.75) * 100)
      ELSE round(((0.25*c1_old + 0.25*c2_old + 0.20*c3 + 0.10*c4_old + 0.10*c6) / 0.90) * 100)
    END AS s_old,
    CASE WHEN mode = 'routine'
      THEN round(((0.25*c2_new + 0.20*c3 + 0.10*c4_new + 0.10*c5 + 0.10*c6) / 0.75) * 100)
      ELSE round(((0.25*c1_new + 0.25*c2_new + 0.20*c3 + 0.10*c4_new + 0.10*c6) / 0.90) * 100)
    END AS s_new
  FROM eval
),
agg AS (
  SELECT
    pid, label, mode,
    count(*) FILTER (WHERE s_old = 100) AS old_100,
    max(s_old) AS old_top,
    count(*) FILTER (WHERE s_old = (SELECT max(x.s_old) FROM scores x WHERE x.pid = scores.pid)) AS old_tied_top,
    count(DISTINCT s_old) AS old_distinct,
    count(*) FILTER (WHERE s_new = 100) AS new_100,
    max(s_new) AS new_top,
    count(*) FILTER (WHERE s_new = (SELECT max(x.s_new) FROM scores x WHERE x.pid = scores.pid)) AS new_tied_top,
    count(DISTINCT s_new) AS new_distinct,
    (SELECT string_agg(product_code, ',' ORDER BY product_code)
     FROM (SELECT x.product_code FROM scores x WHERE x.pid = scores.pid ORDER BY x.s_new DESC, x.product_code LIMIT 3) t) AS new_top3
  FROM scores
  GROUP BY pid, label, mode
)
SELECT pid, label, mode,
       old_100, old_top, old_tied_top, old_distinct,
       new_100, new_top, new_tied_top, new_distinct,
       new_top3
FROM agg
ORDER BY pid;
