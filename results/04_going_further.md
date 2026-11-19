# Results of `sql/04_going_further.sql`

Computed on the DVF extract of the first half of 2020 provided by OpenClassrooms.

## GF1. Sales per month, change from the previous month and running total

| mois | nb_ventes | evolution_pct | cumul_ventes |
|---|---|---|---|
| 2020-01 | 6314 |  | 6314 |
| 2020-02 | 6144 | -2.7 | 12458 |
| 2020-03 | 4318 | -29.7 | 16776 |
| 2020-04 | 2611 | -39.5 | 19387 |
| 2020-05 | 7358 | 181.8 | 26745 |
| 2020-06 | 7424 | 0.9 | 34169 |

## GF2. Mean and median apartment price per square metre by department (at least 30 sales)

| dep_code | dep_nom | nb_ventes | prix_m2_moyen | prix_m2_median |
|---|---|---|---|---|
| 75 | Paris | 4835 | 12,125 | 11,071 |
| 92 | Hauts-de-Seine | 1760 | 7,380 | 6,956 |
| 94 | Val-de-Marne | 1786 | 5,458 | 4,929 |
| 06 | Alpes-Maritimes | 1262 | 4,646 | 4,158 |
| 69 | Rhône | 1341 | 4,070 | 3,886 |
| 93 | Seine-Saint-Denis | 996 | 4,376 | 3,862 |
| 78 | Yvelines | 1386 | 4,100 | 3,824 |
| 17 | Charente-Maritime | 89 | 3,715 | 3,774 |
| 74 | Haute-Savoie | 349 | 4,109 | 3,636 |
| 2A | Corse-du-Sud | 218 | 3,806 | 3,571 |

## GF3. Q11 again, keeping only communes with at least 5 sales

| dep_code | rang | nom_commune | nb_ventes | valeur_fonciere_moyenne |
|---|---|---|---|---|
| 06 | 1 | Mouans-Sartoux | 8 | 476,898.1 |
| 06 | 2 | Villefranche-sur-Mer | 20 | 448,052.5 |
| 06 | 3 | La Roquette-sur-Siagne | 8 | 428,538.88 |
| 13 | 1 | Cassis | 16 | 313,416.88 |
| 13 | 2 | Allauch | 18 | 224,501.11 |
| 13 | 3 | Plan-de-Cuques | 7 | 219,648.57 |
| 33 | 1 | Lège-Cap-Ferret | 22 | 549,500.64 |
| 33 | 2 | Arcachon | 55 | 307,435.93 |
| 33 | 3 | La Teste-de-Buch | 20 | 263,381.7 |
| 59 | 1 | Mouvaux | 9 | 299,232.22 |
| 59 | 2 | Lille | 163 | 206,779.14 |
| 59 | 3 | La Madeleine | 35 | 200,915.94 |
| 69 | 1 | Lyon 2e | 69 | 455,217.27 |
| 69 | 2 | Lyon 6e | 32 | 426,968.25 |
| 69 | 3 | Collonges-au-Mont-d'Or | 6 | 414,816.67 |

## GF4. Concentration of sales: how many communes make half of all transactions

| communes_pour_50_pct_des_ventes | communes_avec_au_moins_une_vente | part_des_communes_pct |
|---|---|---|
| 166 | 3125 | 5.3 |

## GF5. Apartment price per square metre by decile, Ile-de-France against the rest of France

| decile | borne_haute_idf | borne_haute_hors_idf |
|---|---|---|
| 1 | 2,500 | 1,116 |
| 2 | 3,120 | 1,481 |
| 3 | 3,717 | 1,821 |
| 4 | 4,549 | 2,153 |
| 5 | 5,810 | 2,507 |
| 6 | 7,545 | 2,923 |
| 7 | 9,382 | 3,417 |
| 8 | 10,888 | 4,058 |
| 9 | 12,697 | 5,079 |
| 10 | 900,000 | 80,833 |
