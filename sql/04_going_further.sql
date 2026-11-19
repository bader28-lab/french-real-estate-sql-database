/* DATAImmo database: going further
   Questions that were not in the brief, to test the robustness of the delivered answers.
   Techniques: CTEs, LAG, running totals, ROW_NUMBER for medians, NTILE. */


/* GF1. Sales per month, change from the previous month and running total
   The first lockdown (17 March to 11 May 2020) shows in the monthly series, while the
   quarterly comparison of Q7 hides it */
WITH mois AS (
    SELECT strftime('%Y-%m', date_mutation) AS mois,
           COUNT(*)                         AS nb_ventes
    FROM VENTE
    GROUP BY mois
)
SELECT mois,
       nb_ventes,
       ROUND(100.0 * (nb_ventes - LAG(nb_ventes) OVER (ORDER BY mois)) / LAG(nb_ventes) OVER (ORDER BY mois), 1) AS evolution_pct,
       SUM(nb_ventes) OVER (ORDER BY mois)                                                                        AS cumul_ventes
FROM mois
ORDER BY mois;


/* GF2. Mean and median apartment price per square metre by department (at least 30 sales)
   The mean of Q4 is pulled up by the outliers of DQ6; the median is not */
WITH prix AS (
    SELECT c.dep_code,
           v.valeur_fonciere / b.surface_reelle_bati AS prix_m2,
           ROW_NUMBER() OVER (PARTITION BY c.dep_code ORDER BY v.valeur_fonciere / b.surface_reelle_bati) AS rn,
           COUNT(*)     OVER (PARTITION BY c.dep_code)                                                     AS n
    FROM VENTE AS v
    JOIN BIEN AS b    ON b.id_bien = v.id_bien
    JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
    WHERE b.type_local = 'Appartement'
      AND v.valeur_fonciere IS NOT NULL
)
SELECT p.dep_code,
       d.dep_nom,
       p.n                                                      AS nb_ventes,
       ROUND(AVG(p.prix_m2))                                    AS prix_m2_moyen,
       ROUND(AVG(CASE WHEN p.rn IN ((p.n + 1) / 2, (p.n + 2) / 2) THEN p.prix_m2 END)) AS prix_m2_median
FROM prix AS p
JOIN DEPARTEMENT AS d ON d.dep_code = p.dep_code
WHERE p.n >= 30
GROUP BY p.dep_code, d.dep_nom, p.n
ORDER BY prix_m2_median DESC
LIMIT 10;


/* GF3. Q11 again, keeping only communes with at least 5 sales
   7 of the 15 delivered leaders rested on one or two sales */
WITH moyennes_communes AS (
    SELECT c.dep_code,
           c.nom_commune,
           COUNT(v.valeur_fonciere)          AS nb_ventes,
           ROUND(AVG(v.valeur_fonciere), 2) AS valeur_fonciere_moyenne
    FROM VENTE AS v
    JOIN BIEN AS b    ON b.id_bien = v.id_bien
    JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
    WHERE c.dep_code IN ('06', '13', '33', '59', '69')
    GROUP BY c.dep_code, c.id_codedep_codecommune, c.nom_commune
    HAVING COUNT(v.valeur_fonciere) >= 5
),
classement AS (
    SELECT *,
           RANK() OVER (PARTITION BY dep_code ORDER BY valeur_fonciere_moyenne DESC) AS rang
    FROM moyennes_communes
)
SELECT dep_code, rang, nom_commune, nb_ventes, valeur_fonciere_moyenne
FROM classement
WHERE rang <= 3
ORDER BY dep_code, rang;


/* GF4. Concentration of sales: how many communes make half of all transactions */
WITH ventes_commune AS (
    SELECT b.id_codedep_codecommune,
           COUNT(*) AS nb_ventes
    FROM VENTE AS v
    JOIN BIEN AS b ON b.id_bien = v.id_bien
    GROUP BY b.id_codedep_codecommune
),
cumul AS (
    SELECT nb_ventes,
           ROW_NUMBER() OVER (ORDER BY nb_ventes DESC)                       AS rang,
           SUM(nb_ventes) OVER (ORDER BY nb_ventes DESC ROWS UNBOUNDED PRECEDING) AS ventes_cumulees,
           SUM(nb_ventes) OVER ()                                             AS total_ventes,
           COUNT(*)       OVER ()                                             AS nb_communes
    FROM ventes_commune
)
SELECT MIN(rang)                                 AS communes_pour_50_pct_des_ventes,
       MAX(nb_communes)                          AS communes_avec_au_moins_une_vente,
       ROUND(100.0 * MIN(rang) / MAX(nb_communes), 1) AS part_des_communes_pct
FROM cumul
WHERE ventes_cumulees >= total_ventes / 2.0;


/* GF5. Apartment price per square metre by decile, Ile-de-France against the rest of France */
WITH prix AS (
    SELECT CASE WHEN d.reg_code = '11' THEN 'Ile-de-France' ELSE 'Hors Ile-de-France' END AS zone,
           v.valeur_fonciere / b.surface_reelle_bati                                       AS prix_m2
    FROM VENTE AS v
    JOIN BIEN AS b        ON b.id_bien = v.id_bien
    JOIN COMMUNE AS c     ON c.id_codedep_codecommune = b.id_codedep_codecommune
    JOIN DEPARTEMENT AS d ON d.dep_code = c.dep_code
    WHERE b.type_local = 'Appartement'
      AND v.valeur_fonciere IS NOT NULL
),
deciles AS (
    SELECT zone,
           prix_m2,
           NTILE(10) OVER (PARTITION BY zone ORDER BY prix_m2) AS decile
    FROM prix
)
SELECT decile,
       ROUND(MAX(CASE WHEN zone = 'Ile-de-France'      THEN prix_m2 END)) AS borne_haute_idf,
       ROUND(MAX(CASE WHEN zone = 'Hors Ile-de-France' THEN prix_m2 END)) AS borne_haute_hors_idf
FROM deciles
GROUP BY decile
ORDER BY decile;
