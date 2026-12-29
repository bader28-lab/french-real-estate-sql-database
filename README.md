# French Real Estate Sales in SQL: Building and Querying a DVF Database

**Where do property sales happen in France, at what price per square metre, and how far can the averages be trusted?** A normalized SQLite database built from the public DVF land registry extract (34,169 sales, first half of 2020), 12 business questions answered in SQL, then reviewed after delivery: a reproducible pipeline from the source files, enforced constraints, data quality checks and window functions.

### Open online: [Presentation](https://bader.page/french-real-estate-sql-database/) &nbsp;·&nbsp; [SQL queries and results](https://bader.page/french-real-estate-sql-database/sql.html)

[![Title slide of the presentation](images/presentation_preview.png)](deliverables/dataimmo_presentation.pdf)

Project 5 of the OpenClassrooms Data Analyst program · Deliverables are in French; table and column names are kept in French.

## Business context

DATAImmo, the data team of a real estate network (case study), wants a database of property sales to better anticipate the market. The brief:

1. Design the data model from three source files: data dictionary, normalized relational schema.
2. Implement it in an open source database (SQLite), on the first half of 2020 as a proof of concept.
3. Answer 12 questions from the managing director: volumes, price per square metre by region, department and commune, quarterly trend, rankings.

## Key results

Figures from the revised queries, in `results/`.

- **Île-de-France makes 44.6% of apartment sales** (13,995 of 31,378), and Paris apartments average 12,125 € per m², 1.6 times the next department (Hauts-de-Seine, 7,380 €).
- **The quarterly figure hides the lockdown**: sales grew 3.7% from Q1 to Q2, but the monthly series shows April at -39.5% and May at +182%. The question as asked (Q7) gives a reassuring answer to the wrong period.
- **Some rankings rest on almost nothing**: La Réunion ranks 2nd for large apartments on 2 sales, and 7 of the 15 communes in the delivered top 3 by department had only 1 or 2 sales. The revised queries show the volume next to every average.
- **A storage bug biased every price average**: the 18 sales without a value were stored as empty text in the delivered database and counted as 0 € per m². With real NULLs, the 2 room against 3 room gap (Q10) moves from -13.04% to -13.13%.
- **Sales are concentrated**: 166 communes, 5.3% of those with a sale, account for half of all transactions.

## Data

| Source | Content | Rows | Published here |
|---|---|---|---|
| DVF extract, first half of 2020 (provided by OpenClassrooms, from [data.gouv.fr](https://www.data.gouv.fr/fr/datasets/demandes-de-valeurs-foncieres/)) | One row per apartment or house sold: date, value, address, surface, rooms | 34,169 | Raw file: no (contains buyer surnames). Derived `bien.csv` and `vente.csv`: yes |
| Geographic reference ([data.enseignementsup-recherche.gouv.fr](https://data.enseignementsup-recherche.gouv.fr/explore/dataset/fr-esr-referentiel-geographique/)) | Communes, departments, regions | 38,916 | Yes, `data/raw/referentiel_geographique.xlsx` |
| INSEE municipal population | Population by commune | 34,991 | Yes, `data/raw/donnees_communes_insee.xlsx` |

The five tables of the model are in `data/` as CSV. They contain no personal data: the buyer name column of the DVF extract is never read. DVF and the reference files are public data under the French Open Licence (Licence Ouverte).

## Approach

### Data model

```
REGION (1) ──< DEPARTEMENT (1) ──< COMMUNE (1) ──< BIEN (1) ──< VENTE
reg_code PK     dep_code PK         id_codedep_codecommune PK    id_bien PK    id_vente PK
                reg_code FK         dep_code FK, population      commune FK    id_bien FK
                                                                 type, surface date, value

LIGNE_REJETEE: rows refused by a constraint, with the reason
```

The schema as delivered (designed in dbdiagram.io):

![Relational schema as delivered](images/schema_delivered.png)

### Methodological choices

| Decision | Why |
|---|---|
| Property (BIEN) and sale (VENTE) in separate tables | A property can be sold several times. One sale per property in this extract, but the model is ready for the full history |
| Population stored in COMMUNE | Same grain as the commune: a separate table would add a join with no gain |
| Geographic codes as TEXT with a CHECK on length | "01", "2A" and "972" are identifiers. The delivered database stored region codes as integers ("1" for Guadeloupe) |
| Foreign keys enforced (`PRAGMA foreign_keys = ON`) | SQLite ignores them by default: the delivered schema declared relationships that nothing checked |
| CHECK constraints on type, surface, value and date | A zero surface or a misspelled type is refused at load time instead of skewing an average |
| Refused rows kept in `LIGNE_REJETEE`, with a reconciliation | Every source row is either loaded or rejected with a reason. On this extract, none is rejected |
| Grouping by commune code, never by name | 17 commune names with sales are shared by two communes (two Bassens, two Saint-Denis) |
| Volume shown next to every average | An average built on 1 or 2 sales is visible as such |

### After delivery

I reviewed my own work after the defense. Each change is commented next to the query it affects:

- **Pipeline**: the preparation notebook became `scripts/prepare_tables.py`, which rebuilds the five tables from the source files. Its output is identical to the delivered CSV files, apart from region codes now stored on two characters.
- **Business questions** (`sql/02_business_questions.sql`): sales without a value stored as NULL instead of empty text, Q4 computed on all properties as asked (the delivered query kept apartments only), Q9, Q11 and Q12 grouped by commune code, volumes added, repeated subqueries replaced by window functions and CTEs.
- **Data quality checks** (`sql/03_data_quality_checks.sql`): reconciliation, one sale per property, period, missing values, shared commune names, implausible prices per m² (0.7% of apartment sales are under 500 € or over 30,000 € per m²).
- **Going further** (`sql/04_going_further.sql`): monthly trend with `LAG` and a running total, median against mean by department with `ROW_NUMBER`, Q11 with a minimum of 5 sales, concentration of sales, price deciles with `NTILE`.

## Skills

- Design a normalized relational model from flat files: entities, keys, cardinalities, grain
- Write a data dictionary and turn it into a schema with types and constraints
- Prepare and load data with Python and pandas, with a reproducible script
- Write SQL from filters and joins to CTEs and window functions (`RANK`, `LAG`, `NTILE`, running totals)
- Question an average: volume behind it, outliers, mean against median, the period it covers

## Tech stack

| Tool | Use |
|---|---|
| SQLite, SQLiteStudio | Database and query development |
| SQL | Schema, business questions, data quality checks |
| dbdiagram.io | Relational schema |
| Python, pandas, openpyxl | Table preparation from the Excel sources, load, query runner |
| Excel | Data dictionary |

## Repository structure

```
├── sql/
│   ├── 01_schema.sql               Tables, keys and constraints
│   ├── 02_business_questions.sql   The 12 questions, revised
│   ├── 03_data_quality_checks.sql  Checks run after each load
│   └── 04_going_further.sql        CTEs and window functions
├── scripts/
│   ├── prepare_tables.py           Source files to the 5 CSV tables
│   ├── build_database.py           Load with rejects and reconciliation
│   └── run_queries.py              Runs every query, writes results/
├── data/
│   ├── raw/                        Public reference files (the DVF extract is not published)
│   └── *.csv                       The 5 tables of the model
├── results/                        Query results in Markdown
├── deliverables/                   Presentation (PDF) and data dictionary (Excel), in French
├── images/                         Schema and presentation preview
└── requirements.txt
```

## How to reproduce

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python scripts/build_database.py   # creates dataimmo.db from data/*.csv
python scripts/run_queries.py      # writes results/*.md
```

`scripts/prepare_tables.py` rebuilds `data/*.csv` from the source files. It needs the DVF extract in `data/raw/valeurs_foncieres_s1_2020.xlsx`, which is not published; the CSV files are included so the steps above work without it.

The database can then be opened in SQLiteStudio or with `sqlite3 dataimmo.db`.

## Limitations

- **Six months, one of them in lockdown**: the extract covers January to June 2020, so no trend or seasonality can be read from it.
- **Apartments and houses only**: the extract leaves out commercial premises and outbuildings. When a transaction covered several properties, DVF gives the total value, which can land on a single small apartment (9 million € for 10 m²). These outliers are counted, not removed, and the median is shown next to the mean.
- **Average of prices per m²**, as in the delivered work: each sale weighs the same whatever its surface. A ratio of total value to total surface gives a different figure (-11.3% instead of -13.1% for Q10).
- **First postal code only**: a commune with several postal codes keeps the first one seen in DVF.
- **Overseas commune keys**: built as department code plus commune code (972209), not the official INSEE code (97209), to match the reference file.

## Privacy

The DVF extract provided for the project includes a buyer surname column. It is never read by the scripts, and the raw file is excluded from the repository. The published tables contain addresses of sold properties, which are public in DVF, and no names.

## Author

**Bader B.**, Data Analyst in training at OpenClassrooms · [bader.page](https://bader.page) · [LinkedIn](https://www.linkedin.com/in/bader-b-2340a13b6/)
