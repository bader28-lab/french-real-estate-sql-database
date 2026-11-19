# Results of `sql/03_data_quality_checks.sql`

Computed on the DVF extract of the first half of 2020 provided by OpenClassrooms.

## DQ1. Load reconciliation: rows per table, and rows refused by a constraint

| table_cible | nb_lignes |
|---|---|
| REGION | 19 |
| DEPARTEMENT | 109 |
| COMMUNE | 38916 |
| BIEN | 34169 |
| VENTE | 34169 |
| LIGNE_REJETEE | 0 |

## DQ2. Properties without a sale, or sold more than once (expected: none in this extract)

| id_bien | nb_ventes |
|---|---|

*No rows: the check passes.*

## DQ3. Sales outside the first half of 2020 (expected: none)

| id_vente | date_mutation |
|---|---|

*No rows: the check passes.*

## DQ4. Missing values that matter for the analysis

| controle | nb_lignes |
|---|---|
| VENTE sans valeur fonciere | 18 |
| Communes vendues sans population | 0 |
| Communes vendues sans code postal | 0 |

## DQ5. Commune names shared by several communes that have sales: grouping by name merges them

| nom_commune | nb_communes | departements |
|---|---|---|
| Bassens | 2 | 33,73 |
| Chessy | 2 | 69,77 |
| Grigny | 2 | 69,91 |
| La Trinité | 2 | 06,972 |
| Les Angles | 2 | 30,66 |
| Les Forges | 2 | 79,88 |
| Montpeyroux | 2 | 34,63 |
| Périgny | 2 | 17,94 |
| Saint-Denis | 2 | 93,974 |
| Saint-Joseph | 2 | 42,972 |
| Saint-Martin-des-Champs | 2 | 29,78 |
| Saint-Nazaire | 2 | 30,44 |
| Saint-Sauveur | 2 | 05,70 |
| Saint-Vallier | 2 | 26,71 |
| Thoiry | 2 | 01,78 |
| Vernouillet | 2 | 28,78 |
| Vinay | 2 | 38,51 |

## DQ6. Apartment prices per square metre outside a plausible range (500 to 30,000 euros)

| tranche | nb_ventes | part_pct |
|---|---|---|
| moins de 500 | 153 | 0.49 |
| plus de 30 000 | 72 | 0.23 |

## DQ7. Same value on the same day in the same commune, a sign of one transaction split over

| date_mutation | id_codedep_codecommune | valeur_fonciere | nb_biens |
|---|---|---|---|

*No rows: the check passes.*
