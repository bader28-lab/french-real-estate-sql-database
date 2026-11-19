/* DATAImmo database: the 12 business questions
   Revised version of the delivered queries. Comments explain each change.
   Scope of the proof of concept: sales of the first half of 2020 only.
   Price per square metre = valeur_fonciere / surface_reelle_bati, averaged over sales.
   Sales without a declared value (18) are NULL and left out of every price average. */


/* Q1. Total number of apartments sold in the first half of 2020 */
SELECT COUNT(*) AS nb_appartements_vendus
FROM VENTE AS v
JOIN BIEN AS b ON b.id_bien = v.id_bien
WHERE b.type_local = 'Appartement'
  AND v.date_mutation BETWEEN '2020-01-01' AND '2020-06-30';


/* Q2. Apartment sales by region in the first half of 2020
   Change: sorted by number of sales and share of the national total added */
SELECT r.reg_nom,
       COUNT(*)                                           AS nb_ventes,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS part_pct
FROM VENTE AS v
JOIN BIEN AS b        ON b.id_bien = v.id_bien
JOIN COMMUNE AS c     ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN DEPARTEMENT AS d ON d.dep_code = c.dep_code
JOIN REGION AS r      ON r.reg_code = d.reg_code
WHERE b.type_local = 'Appartement'
  AND v.date_mutation BETWEEN '2020-01-01' AND '2020-06-30'
GROUP BY r.reg_code, r.reg_nom
ORDER BY nb_ventes DESC;


/* Q3. Share of apartment sales by number of rooms
   Change: the national total comes from a window function instead of a repeated subquery */
SELECT b.nb_pieces_principales,
       COUNT(*)                                           AS nb_ventes,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS part_pct
FROM VENTE AS v
JOIN BIEN AS b ON b.id_bien = v.id_bien
WHERE b.type_local = 'Appartement'
  AND v.date_mutation BETWEEN '2020-01-01' AND '2020-06-30'
GROUP BY b.nb_pieces_principales
ORDER BY b.nb_pieces_principales;


/* Q4. The 10 departments with the highest price per square metre
   Change: the delivered query kept apartments only, the question covers every property.
   Grouped by department code (a name is not a key) and the number of sales shown,
   so a high average built on a handful of sales is visible */
SELECT d.dep_code,
       d.dep_nom,
       COUNT(v.valeur_fonciere)                               AS nb_ventes,
       ROUND(AVG(v.valeur_fonciere / b.surface_reelle_bati), 2) AS prix_m2_moyen
FROM VENTE AS v
JOIN BIEN AS b        ON b.id_bien = v.id_bien
JOIN COMMUNE AS c     ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN DEPARTEMENT AS d ON d.dep_code = c.dep_code
GROUP BY d.dep_code, d.dep_nom
ORDER BY prix_m2_moyen DESC
LIMIT 10;


/* Q5. Average price per square metre of a house in Ile-de-France */
SELECT COUNT(v.valeur_fonciere)                               AS nb_ventes,
       ROUND(AVG(v.valeur_fonciere / b.surface_reelle_bati), 2) AS prix_m2_moyen
FROM VENTE AS v
JOIN BIEN AS b        ON b.id_bien = v.id_bien
JOIN COMMUNE AS c     ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN DEPARTEMENT AS d ON d.dep_code = c.dep_code
WHERE b.type_local = 'Maison'
  AND d.reg_code = '11';


/* Q6. The 10 most expensive apartments, with region and surface
   Change: commune and price per square metre added, which makes the outliers obvious:
   9 million euros for 10 square metres is not a market price (see DQ6 and DQ7) */
SELECT b.id_bien,
       r.reg_nom,
       c.nom_commune,
       b.surface_reelle_bati,
       v.valeur_fonciere,
       ROUND(v.valeur_fonciere / b.surface_reelle_bati) AS prix_m2
FROM VENTE AS v
JOIN BIEN AS b        ON b.id_bien = v.id_bien
JOIN COMMUNE AS c     ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN DEPARTEMENT AS d ON d.dep_code = c.dep_code
JOIN REGION AS r      ON r.reg_code = d.reg_code
WHERE b.type_local = 'Appartement'
  AND v.valeur_fonciere IS NOT NULL
ORDER BY v.valeur_fonciere DESC, b.id_bien
LIMIT 10;


/* Q7. Change in the number of sales between the first and the second quarter of 2020
   Change: each quarter is counted once in a CTE instead of repeating the same CASE three times */
WITH trimestres AS (
    SELECT SUM(date_mutation BETWEEN '2020-01-01' AND '2020-03-31') AS nb_ventes_t1,
           SUM(date_mutation BETWEEN '2020-04-01' AND '2020-06-30') AS nb_ventes_t2
    FROM VENTE
)
SELECT nb_ventes_t1,
       nb_ventes_t2,
       ROUND(100.0 * (nb_ventes_t2 - nb_ventes_t1) / nb_ventes_t1, 2) AS taux_evolution_pct
FROM trimestres;


/* Q8. Regions ranked by price per square metre of apartments with more than 4 rooms */
WITH prix_region AS (
    SELECT r.reg_nom,
           COUNT(v.valeur_fonciere)                               AS nb_ventes,
           ROUND(AVG(v.valeur_fonciere / b.surface_reelle_bati), 2) AS prix_m2_moyen
    FROM VENTE AS v
    JOIN BIEN AS b        ON b.id_bien = v.id_bien
    JOIN COMMUNE AS c     ON c.id_codedep_codecommune = b.id_codedep_codecommune
    JOIN DEPARTEMENT AS d ON d.dep_code = c.dep_code
    JOIN REGION AS r      ON r.reg_code = d.reg_code
    WHERE b.type_local = 'Appartement'
      AND b.nb_pieces_principales > 4
    GROUP BY r.reg_code, r.reg_nom
)
SELECT RANK() OVER (ORDER BY prix_m2_moyen DESC) AS rang,
       reg_nom,
       nb_ventes,
       prix_m2_moyen
FROM prix_region
ORDER BY rang;


/* Q9. Communes with at least 50 sales in the first quarter of 2020
   Change: grouped by commune code. The delivered query grouped by name, which merges
   homonyms such as the two Bassens (Gironde and Savoie) */
SELECT c.id_codedep_codecommune,
       c.nom_commune,
       COUNT(*) AS nb_ventes
FROM VENTE AS v
JOIN BIEN AS b    ON b.id_bien = v.id_bien
JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE v.date_mutation BETWEEN '2020-01-01' AND '2020-03-31'
GROUP BY c.id_codedep_codecommune, c.nom_commune
HAVING COUNT(*) >= 50
ORDER BY nb_ventes DESC, c.nom_commune;


/* Q10. Difference in price per square metre between 2 room and 3 room apartments
   Change: one pass over the table with conditional averages instead of three subqueries.
   The delivered result (-13.04 %) was biased: the 18 sales without a value were stored as
   empty text, counted as 0 euro per square metre. With real NULLs the result is -13.13 % */
WITH prix_pieces AS (
    SELECT AVG(CASE WHEN b.nb_pieces_principales = 2 THEN v.valeur_fonciere / b.surface_reelle_bati END) AS prix_m2_2p,
           AVG(CASE WHEN b.nb_pieces_principales = 3 THEN v.valeur_fonciere / b.surface_reelle_bati END) AS prix_m2_3p
    FROM VENTE AS v
    JOIN BIEN AS b ON b.id_bien = v.id_bien
    WHERE b.type_local = 'Appartement'
)
SELECT ROUND(prix_m2_2p, 2)                                AS prix_m2_2_pieces,
       ROUND(prix_m2_3p, 2)                                AS prix_m2_3_pieces,
       ROUND(100.0 * (prix_m2_3p - prix_m2_2p) / prix_m2_2p, 2) AS difference_pct
FROM prix_pieces;


/* Q11. Top 3 communes by average property value in departments 06, 13, 33, 59 and 69
   Change: grouped by commune code, and the number of sales shown: several leaders rest on
   one or two sales, which a median or a minimum number of sales would correct (see GF3) */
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


/* Q12. The 20 communes with the most transactions per 1,000 inhabitants (over 10,000 inhabitants)
   Change: grouped by commune code instead of name and population */
WITH transactions AS (
    SELECT c.id_codedep_codecommune,
           c.nom_commune,
           c.ptot,
           COUNT(*) AS nb_transactions
    FROM VENTE AS v
    JOIN BIEN AS b    ON b.id_bien = v.id_bien
    JOIN COMMUNE AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
    WHERE c.ptot > 10000
    GROUP BY c.id_codedep_codecommune, c.nom_commune, c.ptot
)
SELECT nom_commune,
       ptot,
       nb_transactions,
       ROUND(1000.0 * nb_transactions / ptot, 2) AS transactions_pour_1000_hab
FROM transactions
ORDER BY transactions_pour_1000_hab DESC
LIMIT 20;
