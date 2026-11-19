# Results of `sql/02_business_questions.sql`

Computed on the DVF extract of the first half of 2020 provided by OpenClassrooms.

## Q1. Total number of apartments sold in the first half of 2020

| nb_appartements_vendus |
|---|
| 31378 |

## Q2. Apartment sales by region in the first half of 2020

| reg_nom | nb_ventes | part_pct |
|---|---|---|
| Ile-de-France | 13995 | 44.6 |
| Provence-Alpes-Côte d'Azur | 3649 | 11.63 |
| Auvergne-Rhône-Alpes | 3253 | 10.37 |
| Nouvelle-Aquitaine | 1932 | 6.16 |
| Occitanie | 1640 | 5.23 |
| Pays de la Loire | 1357 | 4.32 |
| Hauts-de-France | 1254 | 4 |
| Grand Est | 984 | 3.14 |
| Bretagne | 983 | 3.13 |
| Normandie | 862 | 2.75 |
| Centre-Val de Loire | 696 | 2.22 |
| Bourgogne-Franche-Comté | 376 | 1.2 |
| Corse | 223 | 0.71 |
| Martinique | 94 | 0.3 |
| La Réunion | 44 | 0.14 |
| Guyane | 34 | 0.11 |
| Guadeloupe | 2 | 0.01 |

## Q3. Share of apartment sales by number of rooms

| nb_pieces_principales | nb_ventes | part_pct |
|---|---|---|
| 0 | 30 | 0.1 |
| 1 | 6739 | 21.48 |
| 2 | 9783 | 31.18 |
| 3 | 8966 | 28.57 |
| 4 | 4460 | 14.21 |
| 5 | 1114 | 3.55 |
| 6 | 204 | 0.65 |
| 7 | 54 | 0.17 |
| 8 | 17 | 0.05 |
| 9 | 8 | 0.03 |
| 10 | 2 | 0.01 |
| 11 | 1 | 0 |

## Q4. The 10 departments with the highest price per square metre

| dep_code | dep_nom | nb_ventes | prix_m2_moyen |
|---|---|---|---|
| 75 | Paris | 4840 | 12,129.39 |
| 92 | Hauts-de-Seine | 1813 | 7,415.28 |
| 94 | Val-de-Marne | 1926 | 5,398.78 |
| 06 | Alpes-Maritimes | 1343 | 4,685.25 |
| 93 | Seine-Saint-Denis | 1074 | 4,371.14 |
| 74 | Haute-Savoie | 364 | 4,149.56 |
| 78 | Yvelines | 1586 | 4,126.19 |
| 69 | Rhône | 1412 | 4,063.83 |
| 2A | Corse-du-Sud | 245 | 3,921.65 |
| 33 | Gironde | 1239 | 3,838.74 |

## Q5. Average price per square metre of a house in Ile-de-France

| nb_ventes | prix_m2_moyen |
|---|---|
| 1059 | 3,997.71 |

## Q6. The 10 most expensive apartments, with region and surface

| id_bien | reg_nom | nom_commune | surface_reelle_bati | valeur_fonciere | prix_m2 |
|---|---|---|---|---|---|
| 30603 | Ile-de-France | Paris 16e | 10 | 9,000,000 | 900,000 |
| 5261 | Ile-de-France | Corbeil-Essonnes | 62 | 8,600,000 | 138,710 |
| 3625 | Ile-de-France | Paris  7e | 289 | 8,577,713 | 29,681 |
| 7602 | Ile-de-France | Paris 17e | 42 | 7,620,000 | 181,429 |
| 9988 | Ile-de-France | Paris  6e | 200 | 7,600,000 | 38,000 |
| 17823 | Ile-de-France | Paris  1er | 143 | 7,535,000 | 52,692 |
| 410 | Ile-de-France | Paris 16e | 357 | 7,420,000 | 20,784 |
| 16357 | Ile-de-France | Paris 16e | 241 | 7,200,000 | 29,876 |
| 1924 | Ile-de-France | Paris  1er | 310 | 7,050,000 | 22,742 |
| 19161 | Ile-de-France | Paris  1er | 76 | 6,600,000 | 86,842 |

## Q7. Change in the number of sales between the first and the second quarter of 2020

| nb_ventes_t1 | nb_ventes_t2 | taux_evolution_pct |
|---|---|---|
| 16776 | 17393 | 3.68 |

## Q8. Regions ranked by price per square metre of apartments with more than 4 rooms

| rang | reg_nom | nb_ventes | prix_m2_moyen |
|---|---|---|---|
| 1 | Ile-de-France | 684 | 8,015.09 |
| 2 | La Réunion | 2 | 3,659.83 |
| 3 | Corse | 5 | 3,046.47 |
| 4 | Provence-Alpes-Côte d'Azur | 117 | 3,005.24 |
| 5 | Auvergne-Rhône-Alpes | 185 | 2,768.87 |
| 6 | Nouvelle-Aquitaine | 68 | 2,510.18 |
| 7 | Bretagne | 37 | 2,271.86 |
| 8 | Hauts-de-France | 40 | 2,203.61 |
| 9 | Pays de la Loire | 54 | 2,186.72 |
| 10 | Occitanie | 47 | 2,096.42 |
| 11 | Normandie | 26 | 1,994.25 |
| 12 | Centre-Val de Loire | 31 | 1,428.51 |
| 13 | Grand Est | 76 | 1,313.26 |
| 14 | Bourgogne-Franche-Comté | 26 | 1,068.93 |
| 15 | Martinique | 1 | 564.22 |

## Q9. Communes with at least 50 sales in the first quarter of 2020

| id_codedep_codecommune | nom_commune | nb_ventes |
|---|---|---|
| 75117 | Paris 17e | 228 |
| 75115 | Paris 15e | 215 |
| 75118 | Paris 18e | 209 |
| 06088 | Nice | 173 |
| 75111 | Paris 11e | 169 |
| 75116 | Paris 16e | 165 |
| 33063 | Bordeaux | 157 |
| 75114 | Paris 14e | 146 |
| 75120 | Paris 20e | 127 |
| 44109 | Nantes | 119 |
| 75119 | Paris 19e | 116 |
| 75112 | Paris 12e | 110 |
| 75110 | Paris 10e | 109 |
| 38185 | Grenoble | 106 |
| 75109 | Paris  9e | 106 |
| 92012 | Boulogne-Billancourt | 99 |
| 75113 | Paris 13e | 94 |
| 75107 | Paris  7e | 87 |
| 75106 | Paris  6e | 86 |
| 92004 | Asnières-sur-Seine | 81 |

*48 rows, first 20 shown.*

## Q10. Difference in price per square metre between 2 room and 3 room apartments

| prix_m2_2_pieces | prix_m2_3_pieces | difference_pct |
|---|---|---|
| 4,932.85 | 4,285.37 | -13.13 |

## Q11. Top 3 communes by average property value in departments 06, 13, 33, 59 and 69

| dep_code | rang | nom_commune | nb_ventes | valeur_fonciere_moyenne |
|---|---|---|---|---|
| 06 | 1 | Saint-Jean-Cap-Ferrat | 4 | 968,750 |
| 06 | 2 | Eze | 2 | 655,000 |
| 06 | 3 | Mouans-Sartoux | 8 | 476,898.1 |
| 13 | 1 | Gignac-la-Nerthe | 1 | 330,000 |
| 13 | 2 | Saint-Savournin | 2 | 314,425 |
| 13 | 3 | Cassis | 16 | 313,416.88 |
| 33 | 1 | Lège-Cap-Ferret | 22 | 549,500.64 |
| 33 | 2 | Vayres | 1 | 335,000 |
| 33 | 3 | Arcachon | 55 | 307,435.93 |
| 59 | 1 | Bersée | 1 | 433,202 |
| 59 | 2 | Cysoing | 1 | 408,550 |
| 59 | 3 | Halluin | 4 | 322,250 |
| 69 | 1 | Ville-sur-Jarnioux | 1 | 485,300 |
| 69 | 2 | Lyon 2e | 69 | 455,217.27 |
| 69 | 3 | Lyon 6e | 32 | 426,968.25 |

## Q12. The 20 communes with the most transactions per 1,000 inhabitants (over 10,000 inhabitants)

| nom_commune | ptot | nb_transactions | transactions_pour_1000_hab |
|---|---|---|---|
| Paris  2e | 21735 | 127 | 5.84 |
| Paris  1er | 16055 | 79 | 4.92 |
| Paris  3e | 34306 | 161 | 4.69 |
| Arcachon | 11898 | 55 | 4.62 |
| La Baule-Escoublac | 16797 | 77 | 4.58 |
| Paris  4e | 29390 | 120 | 4.08 |
| Roquebrune-Cap-Martin | 13041 | 52 | 3.99 |
| Paris  8e | 36250 | 139 | 3.83 |
| Sanary-sur-Mer | 17160 | 60 | 3.5 |
| Paris  9e | 60563 | 208 | 3.43 |
| La Londe-les-Maures | 10776 | 37 | 3.43 |
| Paris  6e | 41171 | 139 | 3.38 |
| Saint-Cyr-sur-Mer | 11725 | 38 | 3.24 |
| Chantilly | 11178 | 35 | 3.13 |
| Pornichet | 11440 | 35 | 3.06 |
| Saint-Mandé | 22576 | 69 | 3.06 |
| Paris 10e | 86863 | 264 | 3.04 |
| Menton | 30981 | 91 | 2.94 |
| Saint-Hilaire-de-Riez | 11501 | 33 | 2.87 |
| Vincennes | 50230 | 141 | 2.81 |
