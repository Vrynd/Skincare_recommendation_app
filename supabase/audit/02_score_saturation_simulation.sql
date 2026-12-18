-- ============================================================================
-- SIMULASI SATURASI SKOR 100% (READ-ONLY)
-- ----------------------------------------------------------------------------
-- Mereplikasi rumus mode 'routine' pada edge function get_sunscreen_recommendation
-- untuk skenario input paling umum: tanpa preferensi tekstur & finish.
--
--   skor = round( (0.25*C2 + 0.20*C3 + 0.10*C4 + 0.10*C5 + 0.10*C6) / 0.75 * 100 )
--   C5 = C6 = 1.0 (tanpa preferensi), C4 = 1.0 jika tanpa masalah kulit
--
-- Kolom suitability_level / claim_strength dibaca via to_jsonb() sehingga
-- skrip ini bisa dipakai SEBELUM dan SESUDAH migration 20261218000000
-- untuk membandingkan hasilnya.
--
-- Output yang sehat: n_score_100 kecil dan n_tied_top kecil (ranking tegas).
-- ============================================================================

WITH
skin AS (SELECT skin_type_code FROM public.skin_types),
activity(act) AS (VALUES ('indoor'), ('outdoor_light'), ('outdoor_intense'), ('swim')),
concern(cc) AS (VALUES ('none'), ('acne'), ('hyperpigmentation')),
prod AS (
  SELECT p.product_id, p.product_code, p.is_water_resistant wr, p.is_very_water_resistant vwr,
         p.is_non_comedogenic nc, p.is_oil_free oilfree
  FROM public.products p WHERE p.is_active
),
pst AS (
  SELECT x.product_id, s.skin_type_code,
         COALESCE((to_jsonb(x)->>'suitability_level')::numeric, 1.0) AS lvl
  FROM public.product_skin_types x JOIN public.skin_types s USING (skin_type_id)
),
psc AS (
  SELECT x.product_id, c.skin_concern_code,
         (to_jsonb(x)->>'claim_strength')::numeric AS strength   -- NULL = sebelum migration
  FROM public.product_skin_concerns x JOIN public.skin_concerns c USING (skin_concern_id)
),
scored AS (
  SELECT s.skin_type_code, a.act, c.cc, p.product_code,
    -- C2 Jenis kulit
    COALESCE(
      (SELECT lvl FROM pst WHERE pst.product_id = p.product_id AND pst.skin_type_code = s.skin_type_code),
      CASE WHEN s.skin_type_code = 'normal'
             OR EXISTS (SELECT 1 FROM pst WHERE pst.product_id = p.product_id AND pst.skin_type_code = 'normal')
           THEN 0.6 ELSE 0 END
    ) AS c2,
    -- C3 Aktivitas
    CASE a.act
      WHEN 'indoor'          THEN 1.0
      WHEN 'outdoor_light'   THEN CASE WHEN p.wr OR p.vwr THEN 1.0 ELSE 0.5 END
      WHEN 'outdoor_intense' THEN CASE WHEN p.wr OR p.vwr THEN 1.0 ELSE 0.0 END
      WHEN 'swim'            THEN CASE WHEN p.vwr THEN 1.0 WHEN p.wr THEN 0.5 ELSE 0.0 END
    END AS c3,
    -- C4 Masalah kulit
    CASE
      WHEN c.cc = 'none' THEN 1.0
      ELSE COALESCE(
        (SELECT COALESCE(psc.strength, 1.0) FROM psc
          WHERE psc.product_id = p.product_id AND psc.skin_concern_code = c.cc),
        -- logika lama (sebelum migration): acne terpenuhi lewat flag formula
        CASE WHEN c.cc = 'acne'
              AND NOT EXISTS (SELECT 1 FROM psc WHERE psc.strength IS NOT NULL)
              AND (p.nc OR p.oilfree) THEN 1.0 ELSE 0.0 END)
    END AS c4
  FROM skin s CROSS JOIN activity a CROSS JOIN concern c CROSS JOIN prod p
),
final AS (
  SELECT *, round((0.25*c2 + 0.20*c3 + 0.10*c4 + 0.10 + 0.10) / 0.75 * 100) AS score
  FROM scored
)
SELECT
  skin_type_code AS skin,
  act            AS activity,
  cc             AS concern,
  count(*) FILTER (WHERE score = 100)                        AS n_score_100,
  count(*) FILTER (WHERE score >= 80)                        AS n_highly_recommended,
  max(score)                                                 AS top_score,
  count(*) FILTER (WHERE score = (SELECT max(f2.score) FROM final f2
                                   WHERE f2.skin_type_code = f.skin_type_code
                                     AND f2.act = f.act AND f2.cc = f.cc)) AS n_tied_top,
  count(DISTINCT score)                                      AS n_distinct_scores
FROM final f
GROUP BY skin_type_code, act, cc
ORDER BY n_score_100 DESC, skin, activity, concern;
