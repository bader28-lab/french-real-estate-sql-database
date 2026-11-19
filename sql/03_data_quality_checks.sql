/* DATAImmo database: data quality checks
   A check that returns no rows passes. The others describe what the averages are built on. */


/* DQ1. Load reconciliation: rows per table, and rows refused by a constraint */
SELECT 'REGION' AS table_cible, COUNT(*) AS nb_lignes FROM REGION
UNION ALL SELECT 'DEPARTEMENT', COUNT(*) FROM DEPARTEMENT
UNION ALL SELECT 'COMMUNE', COUNT(*) FROM COMMUNE
UNION ALL SELECT 'BIEN', COUNT(*) FROM BIEN
UNION ALL SELECT 'VENTE', COUNT(*) FROM VENTE
UNION ALL SELECT 'LIGNE_REJETEE', COUNT(*) FROM LIGNE_REJETEE;


/* DQ2. Properties without a sale, or sold more than once (expected: none in this extract) */
SELECT b.id_bien,
       COUNT(v.id_vente) AS nb_ventes
FROM BIEN AS b
LEFT JOIN VENTE AS v ON v.id_bien = b.id_bien
GROUP BY b.id_bien
HAVING COUNT(v.id_vente) <> 1;


/* DQ3. Sales outside the first half of 2020 (expected: none) */
SELECT id_vente, date_mutation
FROM VENTE
WHERE date_mutation NOT BETWEEN '2020-01-01' AND '2020-06-30';


/* DQ4. Missing values that matter for the analysis */
SELECT 'VENTE sans valeur fonciere'          AS controle, COUNT(*) AS nb_lignes FROM VENTE WHERE valeur_fonciere IS NULL
UNION ALL
SELECT 'Communes vendues sans population',   COUNT(DISTINCT c.id_codedep_codecommune)
FROM BIEN AS b JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE c.ptot IS NULL
UNION ALL
SELECT 'Communes vendues sans code postal',  COUNT(DISTINCT c.id_codedep_codecommune)
FROM BIEN AS b JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE c.code_postal IS NULL;


/* DQ5. Commune names shared by several communes that have sales: grouping by name merges them */
SELECT c.nom_commune,
       COUNT(DISTINCT c.id_codedep_codecommune)                         AS nb_communes,
       GROUP_CONCAT(DISTINCT c.dep_code)                                AS departements
FROM BIEN AS b
JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
GROUP BY c.nom_commune
HAVING COUNT(DISTINCT c.id_codedep_codecommune) > 1
ORDER BY c.nom_commune;


/* DQ6. Apartment prices per square metre outside a plausible range (500 to 30,000 euros)
   DVF gives the value of the whole transaction. When a transaction also covers properties
   that are not in this extract (commercial premises, outbuildings), the full price lands
   on the surface of the one apartment kept */
SELECT CASE WHEN v.valeur_fonciere / b.surface_reelle_bati < 500 THEN 'moins de 500'
            ELSE 'plus de 30 000' END                   AS tranche,
       COUNT(*)                                         AS nb_ventes,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM VENTE AS v2 JOIN BIEN AS b2 ON b2.id_bien = v2.id_bien
                                 WHERE b2.type_local = 'Appartement' AND v2.valeur_fonciere IS NOT NULL), 2) AS part_pct
FROM VENTE AS v
JOIN BIEN AS b ON b.id_bien = v.id_bien
WHERE b.type_local = 'Appartement'
  AND (v.valeur_fonciere / b.surface_reelle_bati < 500 OR v.valeur_fonciere / b.surface_reelle_bati > 30000)
GROUP BY tranche;


/* DQ7. Same value on the same day in the same commune, a sign of one transaction split over
   several rows (expected: none). It passes, so the outliers of DQ6 cannot be explained from
   this extract alone: the full DVF file would be needed */
SELECT v.date_mutation,
       b.id_codedep_codecommune,
       v.valeur_fonciere,
       COUNT(*) AS nb_biens
FROM VENTE AS v
JOIN BIEN AS b ON b.id_bien = v.id_bien
WHERE v.valeur_fonciere IS NOT NULL
GROUP BY v.date_mutation, b.id_codedep_codecommune, v.valeur_fonciere
HAVING COUNT(*) > 1
ORDER BY nb_biens DESC, v.valeur_fonciere DESC;
